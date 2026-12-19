package dev.sanskarlogan.netatlas.spike;

import android.app.Activity;
import android.net.ConnectivityManager;
import android.net.LinkProperties;
import android.net.Network;
import android.net.NetworkCapabilities;
import android.os.Bundle;
import android.text.InputType;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import java.io.IOException;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.Socket;

public final class ProbeActivity extends Activity {
    private static final int TIMEOUT_MS = 3000;
    private Button connect;
    private TextView status;

    @Override
    public void onCreate(Bundle savedState) {
        super.onCreate(savedState);
        LinearLayout form = new LinearLayout(this);
        form.setOrientation(LinearLayout.VERTICAL);
        int padding = Math.round(20 * getResources().getDisplayMetrics().density);
        form.setPadding(padding, padding, padding, padding);

        TextView title = new TextView(this);
        title.setText("Net Atlas Wi-Fi Test");
        title.setTextSize(24);
        form.addView(title);

        EditText address = new EditText(this);
        address.setHint("Laptop Wi-Fi IPv4 address");
        address.setSingleLine(true);
        address.setInputType(InputType.TYPE_CLASS_PHONE);
        form.addView(address);

        EditText port = new EditText(this);
        port.setHint("Laptop listener port");
        port.setInputType(InputType.TYPE_CLASS_NUMBER);
        port.setText("42123");
        form.addView(port);

        connect = new Button(this);
        connect.setText("Test over Wi-Fi");
        form.addView(connect);
        status = new TextView(this);
        status.setText("Start the laptop listener, then enter its address.");
        form.addView(status);

        ScrollView screen = new ScrollView(this);
        screen.addView(form);
        setContentView(screen);
        connect.setOnClickListener(view -> startProbe(
                address.getText().toString().trim(), port.getText().toString().trim()));
    }

    private void startProbe(String address, String portText) {
        final byte[] ipv4 = new byte[4];
        final int port;
        try {
            // Parse four numbers locally so no DNS lookup is needed.
            String[] fields = address.split("\\.", -1);
            if (fields.length != ipv4.length) throw new IllegalArgumentException();
            for (int index = 0; index < fields.length; index++) {
                if (!fields[index].matches("[0-9]{1,3}")) throw new IllegalArgumentException();
                int number = Integer.parseInt(fields[index]);
                if (number > 255) throw new IllegalArgumentException();
                ipv4[index] = (byte) number;
            }
            port = Integer.parseInt(portText);
            if (port < 1 || port > 65535) throw new IllegalArgumentException();
        } catch (IllegalArgumentException error) {
            status.setText("Enter a numeric IPv4 address and a port from 1 to 65535.");
            return;
        }

        connect.setEnabled(false);
        status.setText("Connecting through Wi-Fi…");
        // Keep socket work off Android's screen thread.
        new Thread(() -> {
            String result = probe(ipv4, port);
            runOnUiThread(() -> {
                if (isDestroyed()) return;
                status.setText(result);
                connect.setEnabled(true);
            });
        }, "wifi-probe").start();
    }

    private String probe(byte[] address, int port) {
        ConnectivityManager manager = getSystemService(ConnectivityManager.class);
        Network wifi = null;
        for (Network network : manager.getAllNetworks()) {
            NetworkCapabilities caps = manager.getNetworkCapabilities(network);
            // Internet validation is optional. A local hotspot can still carry TCP.
            if (caps == null || !caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)
                    || caps.hasTransport(NetworkCapabilities.TRANSPORT_VPN)) continue;
            if (wifi != null) return "Multiple Wi-Fi connections found. Keep only the test hotspot connected.";
            wifi = network;
        }
        if (wifi == null) return "No Wi-Fi connection found. Join the hotspot and stay connected.";

        LinkProperties link = manager.getLinkProperties(wifi);
        String interfaceName = link == null ? null : link.getInterfaceName();
        if (interfaceName == null) interfaceName = "unavailable";
        // This socket uses Wi-Fi even when mobile data is the phone's default route.
        try (Socket socket = wifi.getSocketFactory().createSocket()) {
            socket.connect(new InetSocketAddress(InetAddress.getByAddress(address), port), TIMEOUT_MS);
            socket.setSoTimeout(TIMEOUT_MS);
            // The laptop sends one byte so we can confirm a reply came back.
            if (socket.getInputStream().read() != 'N') {
                return "TCP connected, but the laptop test reply was missing or unexpected.";
            }
            return "Received laptop reply over Wi-Fi.\nPhone source: "
                    + socket.getLocalAddress().getHostAddress() + "\nInterface: " + interfaceName;
        } catch (IOException error) {
            return "Wi-Fi test failed: " + error.getClass().getSimpleName() + "\n" + error.getMessage();
        }
    }
}
