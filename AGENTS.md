# Net Atlas — project plan and working agreement

## Current work and decisions

- Current phase: Phase 1. Windows CLI verified, and the Android Wi-Fi test APK is built and signed. Running the Android app on the OPPO remains pending.
- Working architecture: Approach 3A — one Flutter application for Windows and Android, a shared Dart networking core, and focused native platform adapters.
- Validate Android networking on a physical phone before investing in the full UI. Adjust the platform boundary based on evidence; do not switch to a full C++ core without discussing the trade-off with the user.
- This project is intended to replace NetScope on the user's resume. Prioritize working networking features, clear design and measured results over technology count.
- Current task scope: verify one outbound TCP connection from the OPPO over offline Wi-Fi while cellular data is enabled. Use the isolated Android spike and the laptop listener. Keep Flutter hosts and the full app deferred. Let the user enter real private addresses on their devices.

## Product goal and boundaries

Build a personal-use, offline-first LAN discovery and diagnostic application. Windows and Android installations must work independently, including on a network without internet access.

The first release should:

- Show the selected interface, local IPv4 address, subnet, gateway and available DNS information.
- Discover reachable IPv4 devices through complementary methods: TCP and service discovery, plus Windows ARP/neighbor resolution and ICMP where supported.
- Show device IP addresses, available hostnames/services, discovery evidence and observation times.
- Support progress, cancellation, clear errors and a responsive interface.
- Save local scan history and user-assigned device names.

Constraints:

- No cloud backend, hosted database, mandatory external recognition API or GCP resources.
- No required external scanner, companion application, rooted Android device or packet-capture driver.
- Development SDKs and packaged libraries are acceptable.
- Scan only networks the user owns or is authorized to inspect.
- Discovery is best effort. Missing responses mean "not detected," not proven offline.
- Windows and Android may expose different capabilities. Android MAC collection and exact device identification are not MVP guarantees.
- Keep observations separate from identity guesses. An IP address alone is not a permanent device identity.
- IPv6, continuous background monitoring, Wake-on-LAN, LAN sync and Windows-assisted Android scanning are deferred.
- Packet capture and per-device bandwidth accounting are outside the initial scope.

## Architecture and responsibilities

- Flutter/Dart application: adaptive UI, app state, device management and scan history.
- Shared Dart core: subnet calculations, bounded scan coordination, portable TCP/UDP and protocol parsing, observation aggregation, progress and cancellation. Keep this independent of Flutter widgets.
- Windows adapter: interface metadata, native ARP/neighbor resolution and ICMP through FFI or a small native wrapper as needed.
- Android adapter: permissions, Wi-Fi selection/binding, network lifecycle and native discovery/socket operations where required. Use Kotlin and a typed bridge such as Pigeon when appropriate.
- Persistence: SQLite, with Drift as the proposed Dart access layer. Each installation owns its database.
- Identification: later, offline rules and bundled vendor data with explicit evidence and uncertainty.

Native socket execution may be needed on Android even with a Dart core. Do not force all networking into Dart if that makes offline Wi-Fi routing unreliable. A full C++ core is not required to use native OS APIs.

## Project folder structure

Paths below are relative to the repository root. `.gitkeep` files preserve reserved directories.

```text
./
  AGENTS.md
  README.md
  .gitignore
  client/                        # Reserved for the Flutter client
    lib/
      bootstrap/                 # Startup, navigation and theme setup
      features/                  # Network selection, scanning, device details, history
      widgets/                   # UI components reused across features
      data/                      # Local persistence and repositories
      utils/                     # Small helpers reused across client features
  packages/
    network_core/
      pubspec.yaml               # Dart package; test is a development dependency
      pubspec.lock               # Resolved package versions for the reproducible spike
      bin/network_probe.dart     # Interface listing and explicit single-endpoint CLI
      lib/tcp_probe.dart         # Bounded, source-address-bound TCP connection
      test/network_probe_test.dart # Focused local-socket and input-validation tests
    network_platform/
      lib/                       # Capability contract and Dart adapter facade
  docs/
    setup.md                     # Toolchain inventory and manual environment setup
  spikes/
    android_wifi/                # Standalone Android Wi-Fi feasibility test and laptop listener
```

The core package implements the CLI spike using `dart:io` and has no runtime package dependencies. The client and platform package remain reserved directories. The Android test uses a single native Java activity and the installed SDK tools. It lives outside the future Flutter app so this test can run before setting up the Flutter Android build.

Gradle Kotlin scripts and CMake files are source-controlled build configuration when platform hosts exist. Their removal now defers that scaffold; do not broadly ignore them later. Keep only required build configuration, with shared rules centralized where practical. Ignore caches, binaries, editor-local settings and machine-specific paths.

Add test directories, assets, tools and additional configuration only for actual features. Replace `.gitkeep` files as real files are added.

Keep feature-specific helpers with their feature. Use `client/lib/utils/` for small helpers actually reused by multiple client features, with filenames that describe their purpose. Keep networking helpers inside the owning shared package so the core never depends on the client. Shared UI components belong in `widgets/`, and business logic belongs in its feature or package rather than accumulating in `utils/`.

When implementation starts, Flutter/Dart dependencies belong in the relevant `pubspec.yaml`. Dart analysis and formatting use Dart/Flutter tooling; Python and Ruff are not application runtime requirements. The requested `requirements.txt` and `ruff.toml` remain planned files. If Python helpers are introduced, record their real dependencies and Ruff configuration then; do not invent dependencies or Python scripts merely to populate these files.

## Implementation phases and acceptance checks

### Phase 0 — planning and documentation [complete]

- Record the working architecture, scope, structure, milestones and testing policy.
- Update the README with the product description and simple architecture.
- Validation: review both documents for consistency; confirm no application folders or code/config files were created.

### Phase 1 — minimal bootstrap and Android feasibility [in progress]

- Inspect available Flutter, Windows and Android build tools; record versions when selected.
- Start the spike with the smallest needed manifest and source files; add shared packages and platform hosts when the spike actually uses them. Avoid a complete generated application or workspace in advance.
- Establish interface metadata and platform capability contracts.
- On a physical Android phone, prove discovery on the selected Wi-Fi with no WAN internet and cellular enabled. Verify actual response traffic, not just the displayed interface.
- Exercise TCP and service discovery, permissions, multicast where needed, network changes and cancellation.
- Prove Windows interface selection and a bounded native neighbor/ICMP operation.
- Build and launch a minimal release bundle/APK on both targets to expose packaging problems early.
- Acceptance: both targets perform a real discovery operation locally; record observations, limitations and how offline Wi-Fi routing is handled. Resolve any blocker before building the full product UI.
- Validation: a few known reachable targets; permission denial or unavailable Wi-Fi; cancellation/network loss during an operation. Keep the results as the first reusable device validation checklist.

### Phase 2 — discovery engine and platform integration [not started]

- Implement subnet enumeration with explicit interface/CIDR selection, address limits and configurable bounded concurrency/timeouts. Never assume every network is a `/24`.
- Combine portable TCP discovery with Windows ARP/ICMP and mDNS/SSDP where supported; add protocols incrementally.
- Emit normalized observations with IP, method, timestamp and optional hostname/service fields. Expose unsupported capabilities explicitly.
- Implement aggregation, progress, resource cleanup and cancellation. Preserve evidence without inventing device identity.
- Acceptance: scan a small authorized LAN on both targets, show incremental results, and stop cleanly without freezing the app.
- Validation: known responsive devices and complementary discovery methods; nonresponding addresses and malformed protocol replies; duplicate observations, subnet boundaries and cancellation with work in flight. Use deterministic fixtures for parsing and coordination, plus a short real-device check for native behavior.

### Phase 3 — usable application and local history [not started]

- Build adaptive desktop/mobile screens for network selection, results, device details and history.
- Show discovery evidence and unknown/unsupported values clearly. Include loading, empty, failure, permission and cancelled states.
- Add SQLite persistence, completed/cancelled scan status and custom device labels. Define conservative label matching so a reused IP does not silently inherit another device's identity.
- Keep scans and database work from blocking the interface; handle app lifecycle changes explicitly.
- Acceptance: independently scan, inspect, save and reopen results on Windows and Android without internet.
- Validation: complete scan-to-history flow and label persistence after restart; scan/storage failure with actionable UI; empty results, partial cancellation and an address reused by a different device. Add only selected widget/integration tests for these user-visible behaviors.

### Phase 4 — offline enrichment and useful diagnostics [not started]

- Add best-effort host/service enrichment, available MAC/vendor information and a small explainable device-category rule set.
- Verify redistribution terms and provenance before bundling vendor data.
- Add bounded user-selected port checks and a versioned export/import format.
- Treat identification as optional evidence-based enrichment; the scanner must remain useful when these fields are unknown.
- Acceptance: enrichment works without external APIs, shows its evidence, and handles missing data; exported records can be imported without corrupting existing records.
- Validation: representative known evidence and an export/import round trip; malformed imports or failed port checks; conflicting fingerprints, missing/randomized MACs and duplicate imported records.

### Phase 5 — release validation and resume evidence [not started]

- Package a Windows release bundle and signed Android APK for personal installation; document prerequisites and signing-secret handling.
- Run one compact end-to-end validation checklist on each target using known devices and documented network settings.
- Measure scan duration, observed coverage, responsiveness and cancellation under the same recorded settings. Router lists are a comparison source, not unquestioned ground truth.
- Verify offline startup, persistence after restart and useful behavior when a feature or permission is unavailable.
- Fix demonstrated problems, update limitations and add setup/use instructions and screenshots. Add a minimal CI workflow for the checks/builds that are useful and practical.
- Acceptance: reproducible local builds, installable applications and recorded real-device results. Resume claims must describe implemented behavior and measured results only.
- Do not repeat every feature test manually; reuse the checklist and add checks only for new release-specific risks.

### Future backlog — outside the first release

- IPv6 discovery, continuous monitoring, Wake-on-LAN and additional diagnostics.
- Manual/LAN synchronization and optional Windows-assisted scanning, while preserving standalone operation.
- A reusable C++ engine only if a concrete consumer, measured limitation or explicit systems-learning goal justifies it.
- Reassess priorities with the user before starting this backlog.

## Testing policy — focused and proportional

- Test feature behavior and meaningful failure modes. Do not generate large test matrices or chase a coverage percentage.
- For each feature, begin with a few representative successful cases, then a few meaningful failure cases, then relevant edge cases. This is a selection guide, not a mandatory case count for every function.
- Prefer a small integration/behavior test when it covers the feature directly. Use unit tests for consequential isolated logic such as subnet boundaries, binary/protocol parsing, aggregation or cancellation state transitions.
- Do not add tests for trivial getters, DTOs, generated bindings, framework behavior, simple pass-through wrappers or implementation details.
- Avoid duplicating the same assertion across unit, widget and end-to-end suites. Add another layer only when it catches a distinct risk.
- Use deterministic fixtures for protocol inputs. Real-device testing establishes OS permissions, routing and multicast behavior that mocks cannot prove.
- Do not assert that a live LAN always contains a fixed device count. Record known responsive targets and explain coverage limits.
- When fixing a bug, add one focused regression test if practical, rather than expanding unrelated tests.
- Run formatting/static analysis and the relevant existing checks. Broaden testing only for a shared change or unresolved risk; do not rerun an unchanged passing suite repeatedly.
- Do not write automated tests for documentation-only changes. Review documentation and changed-file scope instead.

## Working rules and progress tracking

- Work phase by phase; finish the current phase's acceptance checks before expanding scope.
- Use simple interfaces, descriptive names, explicit ownership and minimal dependencies. Split modules when responsibilities require it.
- Keep paths readable and self-explanatory. Do not repeat the application/repository name in subfolders or add redundant nesting such as `apps/app/`.
- Add files and dependencies only for the work currently being implemented. Avoid demo apps, speculative package shells, duplicate configuration and generated platform projects before they are needed.
- Preserve user changes. Do not commit, push, publish or deploy unless the user explicitly requests it.
- Keep the README aligned with implemented behavior. Clearly distinguish planned features from available features.
- After meaningful work, update the current phase, completed items, validation results, blockers and next action here. Do not mark a feature complete based only on compilation or mocked tests when its acceptance requires a real device.
- Report what changed, why, what was verified and any material limitation. Explain unfamiliar Dart/native concepts when relevant.
- Use Command Prompt (`cmd.exe`) for user-facing commands unless PowerShell is required. Explain what each command does and use example addresses in shared instructions.

## Work log

### Phase 1 setup snapshot — December 13, 2026

- Audited installed tools and installed Flutter stable 3.50.3 in `E:\Software\flutter`. Its bundled Dart is 3.14.3.
- Found Java 17.0.12, Git 2.45.2, CMake 3.30.3, Visual Studio C++ tools and Windows SDK 10.0.26100.0. Flutter doctor detects Windows desktop support; no Windows build has run yet.
- Found the existing Android SDK at `E:\Android\android-sdk` with Platform 31, Build Tools 32.0.0, Command-line Tools 7.0 and Platform Tools 33.0.2. Flutter is configured to use it; SDK upgrades and license acceptance remain pending.
- Reduced the repository to documentation, root ignore rules and the agreed folder skeleton at the user's request. Removed generated Android/Windows hosts, the placeholder app, IDE scaffold files, Pub workspace/package manifests, package READMEs and lint configuration.
- The initial folder-only setup was followed by a minimal core CLI spike: enumerate local IPv4 interfaces and attempt one TCP connection from an explicit source IP, with a 1–30000 ms CLI timeout. No sweep, hostname lookup, application payload, permission bridge or database is added.
- Added five files: core manifest, lockfile, CLI, probe implementation and one focused test file. No runtime package dependencies were introduced; the only direct development dependency is `test` (resolved to 1.32.0 from the existing cache).
- Validation passed: `dart analyze` reported no issues; all six focused tests passed. Tests cover real local TCP connections/socket closure without application data, CLI output, refusal, invalid addresses, input bounds and malformed CLI arguments.
- A real interface listing returned Wi-Fi and virtual adapters. A controlled listener bound to this computer's Wi-Fi IPv4 address accepted the CLI probe with that same selected source address. This proves Windows local-IP binding to an owned endpoint, not discovery of another LAN device, offline Wi-Fi routing or Android network selection.
- Actual dropped-packet timeout behavior, permission denial, network loss and explicit cancellation remain unverified. The probe uses the Dart SDK's connection timeout and closes successful sockets immediately; no sweep or continuous scan exists.
- `flutter devices` listed Windows and browser targets only; no Android phone was detected during the audit. Real-device offline routing and discovery are unverified.
- User preference: provide environment-variable instructions for manual setup. Do not edit system/user environment variables automatically. Exact entries and PATH ordering are in `docs/setup.md`.
- The standalone Dart upgrade from 3.9.3 to 3.14.4 resolved the CLI SDK mismatch. Verified that plain `dart` resolves to 3.14.4 on PATH. The README and setup guide use plain `dart` commands in Command Prompt.
- The user confirmed that the Windows CLI connected to the OPPO's Wireless debugging port over Wi-Fi and reported a failed connection after the service was turned off.
- User-reported offline hotspot check: with mobile data off on the Galaxy S24 hotspot, the Windows CLI connected to the OPPO's Wireless debugging listener in 55 ms. The public hostname lookup failed (`curl` exit 6). The user supplied placeholder addresses, so the displayed addresses in that report cannot verify the source address. Android outbound routing remains untested.
- Reproduced the address reporting issue using two addresses that stay on the laptop. With source `127.0.0.2` and destination `127.0.0.1`, the listener saw `127.0.0.2`, but the CLI originally printed `127.0.0.1` in `bound_ipv4`. The connection had already used the correct source. The CLI now reports the requested address after a successful source-bound connection. The updated regression test compares that field with the address seen by the receiver.
- Dart analysis and all six tests passed. Built `packages/network_core/build/network_probe.exe` and repeated the two-address check with the executable. Both the listener and the CLI reported `127.0.0.2`. The compile command emitted a sandbox telemetry-write error after generating the executable, which ran successfully.
- Next, update Android tools, review licenses and add a minimal physical-phone harness. Test an outbound connection from the OPPO to a known listener over the S24 hotspot with the hotspot's mobile data off and the OPPO's cellular data on. Then test service discovery and behavior when the selected Wi-Fi disconnects. Windows ARP/ICMP, subnet/gateway metadata, explicit cancellation and full app packaging also remain pending.
- Built and verified the signature of `spikes/android_wifi/build/net-atlas-wifi-test.apk` with the existing Android SDK and Java 17. The test app opens one socket on Android's Wi-Fi network and checks for a one-byte laptop reply. The Python listener uses the standard library and accepts one connection before stopping. The installed SDK was sufficient for this standalone spike. The Flutter Android toolchain still needs separate setup.
- Physical check pending. Follow `spikes/android_wifi/README.md` to install the APK by USB before switching networks. Check that the OPPO receives the laptop reply while mobile data is enabled on the OPPO and disabled on the hotspot host. Record the outcome without private addresses. Then stop the listener and confirm the app reports a failure.

| Phase | Status | Evidence / next action |
|---|---|---|
| 0 — planning | Complete | `AGENTS.md` and README prepared; proposed structure simplified to `client/` with shared `utils/`; no implementation created. |
| 1 — feasibility | In progress | Windows-to-OPPO TCP passed on the offline hotspot. Android test APK built and signature verified. OPPO-to-laptop routing test pending. |
| 2 — discovery | Not started | Depends on Phase 1 routing and capability findings. |
| 3 — UI and history | Not started | Depends on stable discovery observations and cancellation. |
| 4 — enrichment | Not started | Add only after the standalone scanner is usable. |
| 5 — release | Not started | Package, validate on real devices and record evidence. |

Open implementation details: physical Android phone/OS compatibility, validated minimum Windows version, dependency versions, SDK targets and actual native adapter requirements. Installed tools are recorded above; target support is not yet validated.
