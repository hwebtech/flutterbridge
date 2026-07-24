import 'dart:io';
import 'package:args/command_runner.dart';
import '../github/workflow.dart';
import '../xtool/xtool.dart';
import '../flutter/project.dart';
import '../core/downloader.dart';

class DoctorCommand extends Command {
  @override
  final name = 'doctor';
  
  @override
  final description = 'Check dependencies and ensure environment is ready.';

  @override
  void run() async {
    print('Running FlutterBridge Doctor...');
    print('-------------------------------');

    // Automatically download external dependencies if missing!
    await Downloader.ensureDependencies();
    print('-------------------------------');

    // Check Flutter
    final flutterInstalled = await Process.run('flutter', ['--version']).then((r) => r.exitCode == 0).catchError((_) => false);
    print('${flutterInstalled ? "[\u2713]" : "[x]"} Flutter');

    // Check Git
    final gitInstalled = await Process.run('git', ['--version']).then((r) => r.exitCode == 0).catchError((_) => false);
    print('${gitInstalled ? "[\u2713]" : "[x]"} Git');

    // Check GitHub CLI
    final ghInstalled = await File(Downloader.ghPath).exists();
    print('${ghInstalled ? "[\u2713]" : "[x]"} GitHub CLI (gh)');

    // Check xtool
    final xtoolInstalled = await XTool.isInstalled();
    print('${xtoolInstalled ? "[\u2713]" : "[x]"} xtool');

    // Check go-ios
    final goIosInstalled = await File(Downloader.goIosPath).exists();
    print('${goIosInstalled ? "[\u2713]" : "[x]"} go-ios');

    // Check Flutter project
    final isProject = FlutterProject.isFlutterProject(Directory.current.path);
    print('${isProject ? "[\u2713]" : "[x]"} Inside a Flutter project');
  }
}
