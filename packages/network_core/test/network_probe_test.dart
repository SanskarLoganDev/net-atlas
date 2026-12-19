import 'dart:convert';
import 'dart:io';

import 'package:network_core/tcp_probe.dart';
import 'package:test/test.dart';

const _loopback = '127.0.0.1';
const _probeSource = '127.0.0.2';

void main() {
  test(
    'connects from the selected address and closes the socket without data',
    () async {
      final server = await ServerSocket.bind(_loopback, 0);
      addTearDown(server.close);
      final received = <int>[];
      final peerClosed = server.first.then((peer) async {
        expect(peer.remoteAddress.address, _loopback);
        await for (final bytes in peer) {
          received.addAll(bytes);
        }
        peer.destroy();
      });

      final result = await probeTcp(
        sourceAddress: _loopback,
        targetAddress: _loopback,
        port: server.port,
      );

      expect(result.connected, isTrue);
      expect(result.localAddress, _loopback);
      expect(result.error, isNull);
      await peerClosed.timeout(const Duration(seconds: 3));
      expect(received, isEmpty);
    },
  );

  test('CLI reports the source address seen by the receiving socket', () async {
    final server = await ServerSocket.bind(_loopback, 0);
    addTearDown(server.close);
    // The receiver can see the source IP independently of the CLI output.
    final observedSource = server.first.then((socket) {
      final address = socket.remoteAddress.address;
      socket.destroy();
      return address;
    });

    final process = await Process.run(Platform.resolvedExecutable, [
      'run',
      'bin/network_probe.dart',
      'probe',
      _probeSource,
      _loopback,
      '${server.port}',
      '1000',
    ]);

    expect(process.exitCode, 0, reason: '${process.stderr}');
    final output = jsonDecode(process.stdout as String) as Map<String, dynamic>;
    expect(output['outcome'], 'tcp_connected');
    final peerAddress = await observedSource.timeout(
      const Duration(seconds: 3),
    );
    expect(peerAddress, _probeSource);
    expect(output['bound_ipv4'], peerAddress);
    expect(output['port'], server.port);
  });

  test(
    'refused connection returns an error without claiming a device is offline',
    () async {
      final reservation = await ServerSocket.bind(_loopback, 0);
      final closedPort = reservation.port;
      await reservation.close();

      final result = await probeTcp(
        sourceAddress: _loopback,
        targetAddress: _loopback,
        port: closedPort,
        timeout: const Duration(seconds: 1),
      );

      expect(result.connected, isFalse);
      expect(result.error, isNotEmpty);
      expect(result.localAddress, isNull);
    },
  );

  test(
    'rejects hostnames, IPv6 and wildcard addresses before probing',
    () async {
      for (final invalidAddress in ['localhost', '::1', '0.0.0.0']) {
        await expectLater(
          probeTcp(
            sourceAddress: invalidAddress,
            targetAddress: _loopback,
            port: 80,
          ),
          throwsArgumentError,
        );
        await expectLater(
          probeTcp(
            sourceAddress: _loopback,
            targetAddress: invalidAddress,
            port: 80,
          ),
          throwsArgumentError,
        );
      }
    },
  );

  test('rejects out-of-range ports and unbounded timeout inputs', () async {
    for (final port in [0, 65536]) {
      await expectLater(
        probeTcp(
          sourceAddress: _loopback,
          targetAddress: _loopback,
          port: port,
        ),
        throwsArgumentError,
      );
    }
    for (final timeout in [Duration.zero, const Duration(seconds: 31)]) {
      await expectLater(
        probeTcp(
          sourceAddress: _loopback,
          targetAddress: _loopback,
          port: 80,
          timeout: timeout,
        ),
        throwsArgumentError,
      );
    }
  });

  test(
    'CLI rejects malformed input with a usage error instead of a stack trace',
    () async {
      final process = await Process.run(Platform.resolvedExecutable, [
        'run',
        'bin/network_probe.dart',
        'probe',
        _loopback,
        _loopback,
        'not-a-port',
      ]);

      expect(process.exitCode, 64);
      expect(process.stderr, contains('Invalid arguments:'));
      expect(process.stdout, isEmpty);
      expect(process.stderr, isNot(contains('Unhandled exception')));
    },
  );
}
