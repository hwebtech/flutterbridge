import 'dart:io';
import 'package:args/command_runner.dart';
import '../flutter/project.dart';
import '../github/workflow.dart';

class BuildCommand extends Command {
  @override
  final name = 'build';
  
  @override
  final description = 'Build the Flutter iOS app using GitHub Actions and download the artifact.';

  BuildCommand() {
    argParser.addFlag(
      'release',
      abbr: 'r',
      help: 'Build for release (optimized, unsigned)',
      defaultsTo: false,
    );
  }

  @override
  void run() async {
    final isRelease = argResults?['release'] as bool? ?? false;
    await buildLogic(isRelease: isRelease);
  }

  static Future<void> buildLogic({bool isRelease = false}) async {
    final dir = Directory.current.path;
    
    if (!FlutterProject.isFlutterProject(dir)) {
      print('Error: Current directory is not a Flutter project.');
      exit(1);
    }

    GitHubWorkflow.ensureWorkflowExists(dir);

    print('Checking git status...');
    final gitStatus = await Process.run('git', ['status', '-s']);
    if (gitStatus.stdout.toString().trim().isNotEmpty) {
      print('Warning: You have uncommitted changes. Make sure to commit and push before building.');
    }

    try {
      await GitHubWorkflow.dispatchWorkflow(isRelease: isRelease);
      await GitHubWorkflow.waitForRunCompletion();

      
      // Download to build/ios_unsigned
      final outputDir = Directory('build/ios_unsigned');
      if (!outputDir.existsSync()) {
        outputDir.createSync(recursive: true);
      }
      
      await GitHubWorkflow.downloadArtifact(outputDir.path);
      print('Build complete! Artifact downloaded to \${outputDir.path}/runner-app');
    } catch (e) {
      print('Build failed: \$e');
      exit(1);
    }
  }
}
