# Android Wi-Fi test

This test checks whether the OPPO can reach your Windows laptop over the S24 hotspot while the hotspot has no internet and the OPPO has cellular data enabled. Save these steps before switching networks. You only enter the laptop's address on your own devices.

## Install before going offline

1. On the OPPO, enable **USB debugging** in **Developer options**. Connect the phone to the laptop with a USB data cable. Unlock the phone and approve the USB debugging prompt.
2. Run these commands in **Command Prompt**. `devices` checks the USB connection. The OPPO should be the only entry marked `device`. If it says `unauthorized`, unlock the phone and approve the prompt before running the install command.

   ```cmd
   cd /d "E:\Coding-practice\Projects\net-atlas\spikes\android_wifi"
   "E:\Android\android-sdk\platform-tools\adb.exe" devices
   "E:\Android\android-sdk\platform-tools\adb.exe" -d install -r build\net-atlas-wifi-test.apk
   ```

   `Success` means the APK was installed. Open **Net Atlas Wi-Fi Test** on the OPPO. Unplug the USB cable before testing. The app uses Wi-Fi for the test and USB only for installation.

## Run the test

1. On the **S24**, turn mobile data off, disconnect it from apartment Wi-Fi, and turn on its hotspot. Connect both the laptop and OPPO to this hotspot. Keep the **OPPO's cellular data on** and choose to stay connected if it reports that the Wi-Fi has no internet.
2. On Windows, run the commands below. `curl` checks the laptop's internet connection and should fail. `ipconfig` shows the laptop's addresses. Copy the **IPv4 Address** under **Wireless LAN adapter Wi-Fi**.

   ```cmd
   curl.exe --noproxy "*" --connect-timeout 5 --max-time 8 -I https://example.com
   ipconfig
   ```

3. From the same directory, start the laptop listener. At its prompt, paste the laptop's Wi-Fi IPv4 address. The listener waits up to two minutes for one connection on port **42123**.

   ```cmd
   python listen.py
   ```

4. In **Net Atlas Wi-Fi Test** on the OPPO, type that same **laptop** IP in the address box. Leave the port at **42123** and tap **Test over Wi-Fi**. Keep the app open while it runs.
5. A pass shows **Received laptop reply over Wi-Fi** on the OPPO and **Sent the test reply** on Windows. You can share those messages and the `curl` result while omitting the addresses. Turn off the hotspot when done and restore your previous network and debugging settings.

If the app fails, check that both devices stayed on the hotspot and that you used the laptop's new address. If Windows asks about Python network access, allow it only for your trusted private hotspot if appropriate. Keep Windows Firewall enabled. Rerun `python listen.py` before each attempt because the listener stops after one connection. For a simple failure check, stop the listener with **Ctrl+C**, then tap **Test over Wi-Fi** again and expect a failure message.

To rebuild the test APK, run `build.cmd` from this directory. It uses Android SDK Platform 31, Build Tools 32.0.0 and the existing Java JDK. It signs the APK with a local test key stored in `build/`.
