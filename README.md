# Net Atlas

Net Atlas is a planned offline-first network discovery and diagnostic application for Windows and Android. It will help you discover reachable devices on your local network, inspect their IP addresses and available hostnames/services, and keep a local scan history.

Each installation will work independently, including when the network has no internet connection. No cloud backend, external scanner or rooted Android device is planned.

**Status:** Phase 1 is in progress. A small Dart CLI can list local IPv4 interfaces and attempt one TCP connection from a selected local address. The Flutter UI and native Android/Windows adapters are not implemented. The planned architecture remains Approach 3A: Flutter with a shared Dart core and native platform adapters.

## Planned capabilities

- Display the selected network interface, IPv4 address, subnet, gateway and available DNS information.
- Combine TCP and service discovery with platform-specific methods such as Windows ARP and ICMP.
- Show device IPs, available names/services, discovery evidence and observation times.
- Provide scan progress, cancellation, device details, custom labels and local history.
- Later, add offline identification, selected port checks and export/import.

Discovery is best effort. Firewalls, sleeping devices, network isolation and OS permissions can limit results. A missing response does not prove a device is offline. MAC addresses, manufacturers and exact device models will not always be available, particularly on Android.

## Simple architecture

```text
              Shared Flutter application
       Adaptive Windows / Android UI and app state
                          |
                 Shared Dart scan core
      Coordination, portable protocols and observations
                          |
              Platform capability interface
                  /                   \
         Windows adapter         Android adapter
         FFI / native APIs       Kotlin / native APIs
         Interfaces, ARP, ICMP   Permissions, Wi-Fi routing,
                                native discovery as needed

       App data layer -> local SQLite database per install
       Later enrichment -> bundled offline rules/vendor data
```

The portable core will remain independent of UI widgets. Native adapters will handle OS-specific access and report their supported capabilities. Some Android socket operations may run natively if required for reliable routing over Wi-Fi without internet.

## Development plan

1. Establish the minimal application and prove networking on real Windows and Android devices.
2. Implement bounded discovery, evidence aggregation, progress and cancellation.
3. Build the adaptive UI and local history.
4. Add offline enrichment and selected diagnostics.
5. Package both applications and record real-device validation results.

## Repository structure

```text
client/                    Reserved for the Flutter client
  lib/
    bootstrap/             Startup, navigation and theme setup
    features/              Screens and feature behavior
    widgets/               Shared UI components
    data/                  Persistence and repositories
    utils/                 Shared helpers
packages/
  network_core/           Minimal Dart interface/TCP networking spike
    bin/                  Command-line entry point
    lib/                  TCP probe implementation
    test/                 Focused feature tests
  network_platform/lib/    Reserved for platform integration
docs/                      Toolchain inventory and setup instructions
```

## Run the networking spike

Use Dart 3.14.3 bundled with the installed Flutter SDK. From the repository root:

```powershell
Set-Location packages/network_core
dart pub get
dart run bin/network_probe.dart interfaces
```

Probe one known endpoint on a network you own or are authorized to inspect:

```powershell
dart run bin/network_probe.dart probe 192.168.1.10 192.168.1.1 80 2000
```

Replace the example source IP, target IP and port with your actual values. The last argument is the timeout in milliseconds; it defaults to 2000 and is capped at 30000. The tool outputs JSON evidence and sends no application payload. A failed connection does not prove a device is offline.

From the same package directory, run `dart analyze` and `dart test` for the focused checks. There are no runtime package dependencies; the only direct development dependency is the Dart test runner.

See [development setup](docs/setup.md) for the exact Dart executable path if PATH is not configured. The Android SDK still needs updating; this desktop CLI does not establish Android offline Wi-Fi routing or complete Phase 1.

See [AGENTS.md](AGENTS.md) for phase acceptance checks, the focused testing policy and current work.
