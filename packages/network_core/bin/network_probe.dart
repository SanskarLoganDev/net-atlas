import 'dart:convert';
import 'dart:io';

import 'package:network_core/tcp_probe.dart';

const _usage = '''Usage (from packages/network_core):
  dart run bin/network_probe.dart interfaces
  dart run bin/network_probe.dart probe <source-ipv4> <target-ipv4> <port> [timeout-ms]

Probe one endpoint on a network you own or are authorized to inspect.
The default timeout is 2000 ms; the maximum is 30000 ms.
Exit codes: 0 = success, 1 = connection not established, 64 = invalid arguments,
            69 = interface enumeration failed.
''';

Future<void> main(List<String> arguments) async {
  if (arguments.isEmpty ||
      (arguments.length == 1 && arguments.first == '--help')) {
    stdout.write(_usage);
    return;
  }

  if (arguments.length == 1 && arguments.first == 'interfaces') {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
        includeLinkLocal: false,
      );
      _writeJson([
        for (final interface in interfaces)
          {
            'name': interface.name,
            'index': interface.index,
            'ipv4': [
              for (final address in interface.addresses) address.address,
            ],
          },
      ]);
    } on SocketException catch (error) {
      stderr.writeln('Could not list interfaces: ${error.message}');
      exitCode = 69;
    }
    return;
  }

  if (arguments.first != 'probe' ||
      (arguments.length != 4 && arguments.length != 5)) {
    stderr.write(_usage);
    exitCode = 64;
    return;
  }

  try {
    final port = int.tryParse(arguments[3]);
    final timeoutMs = arguments.length == 5 ? int.tryParse(arguments[4]) : 2000;
    if (port == null ||
        timeoutMs == null ||
        timeoutMs < 1 ||
        timeoutMs > 30000) {
      throw ArgumentError(
        'Port must be an integer; timeout must be 1–30000 ms.',
      );
    }
    final result = await probeTcp(
      sourceAddress: arguments[1],
      targetAddress: arguments[2],
      port: port,
      timeout: Duration(milliseconds: timeoutMs),
    );
    _writeJson({
      'source_ipv4': arguments[1],
      'target_ipv4': arguments[2],
      'port': port,
      'outcome': result.connected
          ? 'tcp_connected'
          : 'connection_not_established',
      'elapsed_ms': result.elapsed.inMilliseconds,
      if (result.localAddress != null) 'bound_ipv4': result.localAddress,
      if (result.error != null) 'error': result.error,
      if (result.errorCode != null) 'os_error_code': result.errorCode,
    });
    if (!result.connected) exitCode = 1;
  } on ArgumentError catch (error) {
    stderr.writeln('Invalid arguments: $error');
    exitCode = 64;
  }
}

void _writeJson(Object value) {
  stdout.writeln(const JsonEncoder.withIndent('  ').convert(value));
}
