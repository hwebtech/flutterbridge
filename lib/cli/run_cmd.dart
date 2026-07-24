import 'dart:io';
import 'package:args/command_runner.dart';
import 'build.dart';
import 'install.dart';
import '../device/go_ios.dart';

class RunCommand extends Command {
  @override
  final name = 'run';
  
  @override
  final description = 'Build, sign, deploy, and attach for Hot Reload.';

  @override
  void run() async {
    print('Starting flutterbridge run workflow...');
    
    await BuildCommand.buildLogic();
    await InstallCommand.installLogic();
    
    print('App installed. Starting Hot Reload proxy...');
    
    if (await GoIos.isInstalled()) {
      // NOTE: We assume the bundle ID is known, but for generic use we might parse it from Info.plist
      final localPort = await GoIos.startHotReloadProxy('com.example.app');
      if (localPort != null) {
        print('Ready! Attaching Flutter to device...');
        final attachProcess = await Process.start(
          'flutter',
          ['attach', '--debug-uri', 'http://127.0.0.1:\$localPort/'],
          mode: ProcessStartMode.inheritStdio,
        );
        await attachProcess.exitCode;
      }
    } else {
      print('Warning: go-ios is not installed. Skipping Hot Reload.');
      print('Please install go-ios (e.g. `npm install -g go-ios`) for hot reload support.');
    }
    
    print('Run workflow completed successfully!');
  }
}
