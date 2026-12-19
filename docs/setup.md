# Development setup

Setup snapshot: December 13, 2026. The first networking spike is a pure Dart CLI in `packages/network_core`. Flutter UI, platform hosts and native bindings remain deferred.

## Installed tools

| Tool | Location / version | Status |
|---|---|---|
| Flutter | `E:\Software\flutter`, stable 3.50.3 | Installed during setup |
| Flutter's Dart | `E:\Software\flutter\bin\cache\dart-sdk`, 3.14.3 | Bundled with Flutter |
| Standalone Dart | `C:\tools\dart-sdk`, 3.14.4 | Resolves via `dart` on PATH and supports the CLI spike |
| Git | 2.45.2.windows.1 | Available |
| CMake | 3.30.3 | Available |
| Visual Studio | Community 2022 17.3.4 and Build Tools 2022 17.14.20 | C++ tools installed; Flutter doctor detects Windows support |
| Windows SDK | 10.0.26100.0 | Detected by Flutter doctor |
| Java | `E:\Software\Java\jdk-17`, 17.0.12 | Available; Android build compatibility not yet verified |
| Android SDK | `E:\Android\android-sdk` | Existing API 31 / Build Tools 32.0.0; upgrade needed |
| Android command-line tools | 7.0 | Existing installation; update needed |
| ADB | Platform Tools 33.0.2 | Installed but not on PATH |
| Python | 3.13.13 | Available; not required by the application |
| Ruff | Not found | Not needed until Python helpers exist |

Flutter is configured to use the existing Android SDK. No system or user environment variables were changed during setup.

## Environment variables to add manually

Open **Edit environment variables for your account** in the Windows Start menu. Make these changes under **User variables**; no system-wide edits are necessary.

| User variable | Value |
|---|---|
| `ANDROID_HOME` | `E:\Android\android-sdk` |
| `JAVA_HOME` | `E:\Software\Java\jdk-17` |

Edit the user `Path` variable and add these separate entries:

```text
E:\Software\flutter\bin
E:\Android\android-sdk\platform-tools
```

Keep `C:\tools\dart-sdk\bin` on your user **Path** to use standalone Dart for the CLI. Java's `bin` is already on the system PATH.

Do not add `FLUTTER_ROOT` or `ANDROID_SDK_ROOT`; they are not needed for this setup. If you later want `sdkmanager` on PATH, add the actual `cmdline-tools\latest\bin` directory after updating the command-line tools. Do not add a directory that has not been installed.

Close and reopen terminals/editors, then verify:

```cmd
where.exe flutter
where.exe dart
dart --version
flutter --version
java -version
adb version
flutter doctor -v
```

`where.exe dart` shows which executable Command Prompt finds first. `dart --version` currently reports standalone Dart 3.14.4. `flutter --version` reports Flutter's bundled Dart separately.

## Android prerequisites still pending

- Update the existing SDK with Android SDK Platform 36 and compatible current Build Tools/Command-line Tools, as required by the installed Flutter toolchain. Select and record project SDK levels when the Android host is added.
- Review and accept Android SDK licenses with `flutter doctor --android-licenses` after updating the tools.
- Connect a physical Android phone, enable USB debugging and authorize the development computer on the phone. `flutter devices` currently lists desktop/browser targets only.
- Install NDK/CMake components if required by the generated Android build or later native adapters; no emulator is required for the real-phone networking spike.
- Check actual phone compatibility and build requirements when adding the Android host. Configure release signing when packaging is needed.

Follow the official [Android setup guide](https://docs.flutter.dev/platform-integration/android/setup) and [Windows setup guide](https://docs.flutter.dev/platform-integration/windows/setup) when updating tooling.

## Run and validate the current spike

Run these commands in Command Prompt with Dart 3.14.3 or newer within the 3.x series on PATH.

```cmd
cd /d "E:\Coding-practice\Projects\net-atlas\packages\network_core"
dart pub get
dart run bin/network_probe.dart interfaces
dart analyze
dart test
```

`pub get --offline` may be used when the test dependency is already cached. Commit the core package's `pubspec.lock` once resolved. No root workspace or Flutter dependency is needed for this step.

The `interfaces` command returns adapter names, indices and IPv4 addresses. It does not yet return subnet, gateway or DNS metadata. Select the intended Wi-Fi/Ethernet address rather than assuming a VPN or virtual adapter is the LAN interface.

The probe command takes a source IPv4, target IPv4, TCP port and optional timeout in milliseconds. Example values below must be replaced with a known endpoint you are authorized to inspect:

```cmd
dart run bin/network_probe.dart probe 192.168.1.10 192.168.1.20 37123 2000
```

The probe binds its local IP and immediately closes a successful connection without sending application data. Exit codes are 0 for success/help/interface listing, 1 for a connection not established, 64 for invalid input and 69 for interface-listing failure. Preserve OS error evidence; refusal, timeout and other errors are not equivalent to a device being offline.

Local IP binding in Dart is not proof of Android Wi-Fi network selection. Offline Wi-Fi with cellular enabled, permissions, multicast/service discovery, network changes and cancellation still require a physical-phone spike.

## Next implementation steps

Introduce native adapters and platform hosts only when the next real networking operation needs them. Add a multi-package workspace only when the client starts consuming shared code.

When adding an Android or Windows host, retain its necessary Gradle/CMake build configuration in source control. Ignore build output, caches and local machine settings. Add no demo functionality or extra platform targets.

First-time tool/dependency setup may need downloads; offline operation is a runtime requirement for the finished application.

## Verification so far

- Flutter SDK initialization and toolchain diagnostics completed; Windows desktop support is detected.
- The core package now contains the current CLI, a TCP probe and a focused test file. Generated platform projects, placeholder UI, root workspace and lint configuration remain absent.
- Installed SDKs remain available outside the repository. Manual environment-variable instructions remain applicable.
- The core test dependency resolved from the existing local cache with `pub get --offline`; no package download was needed. The lockfile records the resolved versions.
- `dart analyze` reported no issues and all six focused feature tests passed. The test runner needed access to the normal Dart package cache outside the execution sandbox.
- Interface listing succeeded on Windows. A temporary listener on this computer's Wi-Fi address accepted the CLI probe and confirmed the selected source IP. No other device was probed in this check.
- These checks do not establish actual dropped-packet timeout behavior, Android Wi-Fi binding, offline Wi-Fi with cellular enabled, service discovery or cancellation. Those remain Phase 1 follow-up work.
- No application window or APK has been launched. Android discovery/routing and full-LAN discovery remain unverified.
