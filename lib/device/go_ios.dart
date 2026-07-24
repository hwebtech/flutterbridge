import 'dart:io';
import 'dart:async';
import 'dart:convert';
import '../core/downloader.dart';

class GoIos {
  static Future<bool> isInstalled() async {
    return File(Downloader.goIosPath).existsSync();
  }

  /// Starts syslog, waits for the Observatory URL, parses the port, and forwards it.
  /// Returns the local port that is successfully forwarded.
  static Future<int?> startHotReloadProxy(String bundleId) async {
    print('Starting go-ios syslog to find Dart VM Service...');
    
    final syslogProcess = await Process.start(Downloader.goIosPath, ['syslog']);
    final completer = Completer<int?>();

    // Listen to syslog output
    syslogProcess.stdout.transform(utf8.decoder).transform(LineSplitter()).listen((line) async {
      // Look for: "The Dart VM service is listening on http://127.0.0.1:XXXXX/"
      if (line.contains('Dart VM service is listening on http://127.0.0.1:')) {
        final regExp = RegExp(r'http://127\.0\.0\.1:(\d+)/');
        final match = regExp.firstMatch(line);
        if (match != null) {
          final remotePort = int.tryParse(match.group(1)!);
          if (remotePort != null) {
            print('Found Dart VM service on device port \$remotePort!');
            
            // Forward the port using go-ios
            final localPort = remotePort; // Map 1:1 for simplicity
            print('Forwarding device port \$remotePort to localhost:\$localPort...');
            
            // We launch ios forward in the background
            Process.start(Downloader.goIosPath, ['forward', localPort.toString(), remotePort.toString()]);
            
            if (!completer.isCompleted) {
              completer.complete(localPort);
            }
            
            // We can kill the syslog process now since we got what we needed
            syslogProcess.kill();
          }
        }
      }
    });

    return completer.future.timeout(Duration(seconds: 30), onTimeout: () {
      print('Timed out waiting for Dart VM service URL in syslog.');
      syslogProcess.kill();
      return null;
    });
  }
}
