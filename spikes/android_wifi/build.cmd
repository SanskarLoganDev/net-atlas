@echo off
setlocal
cd /d "%~dp0" || exit /b 1
if not defined ANDROID_HOME set "ANDROID_HOME=E:\Android\android-sdk"
if not defined JAVA_HOME set "JAVA_HOME=E:\Software\Java\jdk-17"
set "TOOLS=%ANDROID_HOME%\build-tools\32.0.0"
set "PLATFORM=%ANDROID_HOME%\platforms\android-31\android.jar"
set "PATH=%JAVA_HOME%\bin;%PATH%"

if not exist "%PLATFORM%" (
  echo Android SDK Platform 31 was not found under ANDROID_HOME.
  exit /b 1
)
if not exist "%TOOLS%\aapt2.exe" (
  echo Android Build Tools 32.0.0 were not found under ANDROID_HOME.
  exit /b 1
)
if not exist "%JAVA_HOME%\bin\javac.exe" (
  echo A Java JDK was not found under JAVA_HOME.
  exit /b 1
)

if not exist build mkdir build
javac --release 8 -encoding UTF-8 -classpath "%PLATFORM%" -d build ProbeActivity.java || exit /b 1
rem The older SDK launchers use a Java option that Java 17 removed.
java -cp "%TOOLS%\lib\d8.jar" com.android.tools.r8.D8 --lib "%PLATFORM%" --min-api 23 --output build build\dev\sanskarlogan\netatlas\spike\ProbeActivity.class || exit /b 1
"%TOOLS%\aapt2.exe" link -I "%PLATFORM%" --manifest AndroidManifest.xml -o build\unsigned.apk || exit /b 1
jar uf build\unsigned.apk -C build classes.dex || exit /b 1
"%TOOLS%\zipalign.exe" -f 4 build\unsigned.apk build\aligned.apk || exit /b 1

rem This local key signs the test APK only. It stays in the ignored build folder.
if not exist build\debug.jks (
  keytool -genkeypair -keystore build\debug.jks -storepass android -keypass android -alias androiddebugkey -dname "CN=Net Atlas Local Test" -keyalg RSA -keysize 2048 -validity 3650 || exit /b 1
)
java -jar "%TOOLS%\lib\apksigner.jar" sign --ks build\debug.jks --ks-pass pass:android --out build\net-atlas-wifi-test.apk build\aligned.apk || exit /b 1
java -jar "%TOOLS%\lib\apksigner.jar" verify --verbose build\net-atlas-wifi-test.apk || exit /b 1
echo Test APK: build\net-atlas-wifi-test.apk
