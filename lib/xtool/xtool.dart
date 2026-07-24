import 'dart:io';
import '../core/downloader.dart';

class XTool {
  static Future<ProcessResult> _run(List<String> args) async {
    return Process.run(Downloader.xtoolPath, args);
  }

  static Future<bool> isInstalled() async {
    return File(Downloader.xtoolPath).existsSync();
  }

  static Future<void> auth() async {
    final process = await Process.start(
      Downloader.xtoolPath,
      ['auth', 'login'],
      mode: ProcessStartMode.inheritStdio,
    );
    await process.exitCode;
  }

  static Future<void> listDevices() async {
    final process = await Process.start(
      Downloader.xtoolPath,
      ['devices'],
      mode: ProcessStartMode.inheritStdio,
    );
    await process.exitCode;
  }

  static Future<void> install(String appPath) async {
    final process = await Process.start(
      Downloader.xtoolPath,
      ['install', appPath],
      mode: ProcessStartMode.inheritStdio,
    );
    final exitCode = await process.exitCode;
    if (exitCode != 0) {
      throw Exception('xtool install failed with exit code \$exitCode');
    }
  }
}
