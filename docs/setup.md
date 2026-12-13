# Development setup

Setup snapshot: December 13, 2026. The repository contains documentation and the agreed folder skeleton. Application source, package manifests and platform build projects are deferred until the first networking spike needs them.

## Installed tools

| Tool | Location / version | Status |
|---|---|---|
| Flutter | `E:\Software\flutter`, stable 3.50.3 | Installed during setup |
| Flutter's Dart | `E:\Software\flutter\bin\cache\dart-sdk`, 3.14.3 | Use for this workspace |
| Standalone Dart | `C:\tools\dart-sdk`, 3.9.3 | Existing installation; currently on user PATH |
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

Move `E:\Software\flutter\bin` above the existing `C:\tools\dart-sdk\bin` entry in **user Path**. This selects Flutter's bundled Dart for the project while retaining the standalone installation. Java's `bin` is already on system PATH, so another Java PATH entry is unnecessary.

Do not add `FLUTTER_ROOT` or `ANDROID_SDK_ROOT`; they are not needed for this setup. If you later want `sdkmanager` on PATH, add the actual `cmdline-tools\latest\bin` directory after updating the command-line tools. Do not add a directory that has not been installed.

Close and reopen terminals/editors, then verify:

```powershell
where.exe flutter
where.exe dart
flutter --version
java -version
adb version
flutter doctor -v
```

The first Dart result should be under `E:\Software\flutter\bin`, and `flutter --version` should report Dart 3.14.3.

## Android prerequisites still pending

- Update the existing SDK with Android SDK Platform 36 and compatible current Build Tools/Command-line Tools, as required by the installed Flutter toolchain. Select and record project SDK levels when the Android host is added.
- Review and accept Android SDK licenses with `flutter doctor --android-licenses` after updating the tools.
- Connect a physical Android phone, enable USB debugging and authorize the development computer on the phone. `flutter devices` currently lists desktop/browser targets only.
- Install NDK/CMake components if required by the generated Android build or later native adapters; no emulator is required for the real-phone networking spike.
- Check actual phone compatibility and build requirements when adding the Android host. Configure release signing when packaging is needed.

Follow the official [Android setup guide](https://docs.flutter.dev/platform-integration/android/setup) and [Windows setup guide](https://docs.flutter.dev/platform-integration/windows/setup) when updating tooling.

## When implementation resumes

Add the first package manifest and source files for the concrete networking spike. Introduce shared packages, lint configuration and platform hosts only as the spike uses them. Document dependency, analysis and build commands once those files exist; running them against the current folder skeleton is not supported.

When adding an Android or Windows host, retain its necessary Gradle/CMake build configuration in source control. Ignore build output, caches and local machine settings. Add no demo functionality or extra platform targets.

First-time tool/dependency setup may need downloads; offline operation is a runtime requirement for the finished application.

## Verification so far

- Flutter SDK initialization and toolchain diagnostics completed; Windows desktop support is detected.
- The repository was reduced to documentation, ignore rules and reserved directories. Generated platform projects, placeholder code, Pub workspace/package manifests and lint configuration were removed.
- Installed SDKs remain available outside the repository. Manual environment-variable instructions remain applicable.
- Application dependency resolution, static analysis and builds are deferred until actual implementation files are added.
- No application window or APK was launched, no network scan was run, and no feature tests were added.
