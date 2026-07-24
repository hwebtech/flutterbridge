import 'dart:io';
import 'package:args/command_runner.dart';
import '../xtool/xtool.dart';
import '../core/downloader.dart';

class LoginCommand extends Command {
  @override
  final name = 'login';
  
  @override
  final description = 'Authenticate with Apple Developer and GitHub.';

  @override
  void run() async {
    print('Starting Apple Developer Authentication...');
    await XTool.auth();
    
    print('\nStarting GitHub CLI Authentication...');
    final process = await Process.start(
      Downloader.ghPath,
      ['auth', 'login'],
      mode: ProcessStartMode.inheritStdio,
    );
    await process.exitCode;
    
    print('\nAuthentication complete!');
  }
}

class DevicesCommand extends Command {
  @override
  final name = 'devices';
  
  @override
  final description = 'List connected iOS devices using xtool.';

  @override
  void run() async {
    print('Fetching connected devices...');
    await XTool.listDevices();
  }
}
