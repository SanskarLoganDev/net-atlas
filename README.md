# Net Atlas

Net Atlas is a planned offline-first network discovery and diagnostic application for Windows and Android. It will help you discover reachable devices on your local network, inspect their IP addresses and available hostnames/services, and keep a local scan history.

Each installation will work independently, including when the network has no internet connection. No cloud backend, external scanner or rooted Android device is planned.

**Status:** Phase 1 setup is in progress. The toolchain has been audited; the repository currently contains documentation and a folder skeleton. Application source and build configuration will be added for the first networking spike. The planned architecture is Approach 3A: Flutter with a shared Dart core and native Windows/Android adapters.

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
  network_core/lib/        Reserved for portable networking code
  network_platform/lib/    Reserved for platform integration
docs/                      Toolchain inventory and setup instructions
```

See [development setup](docs/setup.md) for installed tools and environment variables to add manually. The Android SDK needs updating. Build files, dependencies, tests and Python tooling will be added only as the implementation needs them; there is no runnable application yet.

See [AGENTS.md](AGENTS.md) for phase acceptance checks, the focused testing policy and current work.
