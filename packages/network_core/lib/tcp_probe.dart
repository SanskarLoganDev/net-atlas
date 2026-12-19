import 'dart:io';

/// Evidence from a single TCP connection attempt, not a device-online verdict.
class TcpProbeResult {
  const TcpProbeResult({
    required this.connected,
    required this.elapsed,
    this.localAddress,
    this.error,
    this.errorCode,
  });

  final bool connected;
  final Duration elapsed;
  final String? localAddress;
  final String? error;
  final int? errorCode;
}

/// Opens and immediately closes one TCP connection without sending app data.
///
/// Binding a local IP is not proof of Android Wi-Fi network binding. That needs
/// separate validation with Android's network selection APIs on a real phone.
Future<TcpProbeResult> probeTcp({
  required String sourceAddress,
  required String targetAddress,
  required int port,
  Duration timeout = const Duration(seconds: 2),
}) async {
  final source = _parseIpv4(sourceAddress, 'sourceAddress');
  final target = _parseIpv4(targetAddress, 'targetAddress');
  if (port < 1 || port > 65535) {
    throw ArgumentError.value(port, 'port', 'must be between 1 and 65535');
  }
  if (timeout <= Duration.zero || timeout > const Duration(seconds: 30)) {
    throw ArgumentError.value(
      timeout,
      'timeout',
      'must be greater than 0 and at most 30 seconds',
    );
  }

  final stopwatch = Stopwatch()..start();
  Socket? socket;
  try {
    // The SDK timeout cancels pending connection attempts, rather than merely
    // abandoning a Future while its socket continues connecting in the background.
    socket = await Socket.connect(
      target,
      port,
      sourceAddress: source,
      timeout: timeout,
    );
    return TcpProbeResult(
      connected: true,
      elapsed: stopwatch.elapsed,
      // This connection succeeded after binding the requested local IP.
      localAddress: source.address,
    );
  } on SocketException catch (error) {
    return TcpProbeResult(
      connected: false,
      elapsed: stopwatch.elapsed,
      error: error.message,
      errorCode: error.osError?.errorCode,
    );
  } finally {
    socket?.destroy();
    stopwatch.stop();
  }
}

InternetAddress _parseIpv4(String value, String name) {
  final address = InternetAddress.tryParse(value);
  if (address == null || address.type != InternetAddressType.IPv4) {
    throw ArgumentError.value(value, name, 'must be a numeric IPv4 address');
  }
  if (address.isMulticast ||
      address.address == '0.0.0.0' ||
      address.address == '255.255.255.255') {
    throw ArgumentError.value(
      value,
      name,
      'must be a specific unicast IPv4 address',
    );
  }
  return address;
}
