import 'dart:io';
import 'package:path/path.dart' as p;
import 'dart:convert';
import '../core/downloader.dart';

class GitHubWorkflow {
  static const String workflowFileName = 'flutterbridge.yml';
  static const String workflowContent = '''
name: FlutterBridge Build

on:
  workflow_dispatch:
    inputs:
      build_type:
        description: 'Build type (debug or release)'
        required: true
        default: 'debug'

jobs:
  build:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Cache pub dependencies
        uses: actions/cache@v3
        with:
          path: ~/.pub-cache
          key: \${{ runner.os }}-pub-\${{ hashFiles('**/pubspec.yaml') }}
          restore-keys: |
            \${{ runner.os }}-pub-

      - name: Cache CocoaPods
        uses: actions/cache@v3
        with:
          path: ios/Pods
          key: \${{ runner.os }}-pods-\${{ hashFiles('**/Podfile.lock') }}
          restore-keys: |
            \${{ runner.os }}-pods-

      - name: Set up Flutter
        uses: subosito/flutter-action@v2
        with:
          channel: 'stable'
          
      - name: Install Dependencies
        run: flutter pub get
        
      - name: Build iOS
        run: flutter build ios --\${{ github.event.inputs.build_type }} --no-codesign
        
      - name: Zip App Bundle
        run: |
          cd build/ios/iphoneos
          zip -r Runner.app.zip Runner.app
          
      - name: Upload Artifact
        uses: actions/upload-artifact@v4
        with:
          name: runner-app
          path: build/ios/iphoneos/Runner.app.zip
          retention-days: 1
''';

  static Future<void> ensureWorkflowExists(String directory, {Function(String)? onLog}) async {
    final workflowDir = Directory(p.join(directory, '.github', 'workflows'));
    if (!workflowDir.existsSync()) {
      workflowDir.createSync(recursive: true);
    }
    
    final workflowFile = File(p.join(workflowDir.path, workflowFileName));
    if (!workflowFile.existsSync()) {
      workflowFile.writeAsStringSync(workflowContent);
      onLog?.call('Created GitHub workflow at .github/workflows/\$workflowFileName');
      
      onLog?.call('Auto-committing and pushing the workflow file...');
      await Process.run('git', ['add', '.github/workflows/\$workflowFileName']);
      await Process.run('git', ['commit', '-m', 'Add FlutterBridge workflow']);
      final pushResult = await Process.run('git', ['push']);
      
      if (pushResult.exitCode == 0) {
        onLog?.call('Successfully pushed workflow to GitHub!');
      } else {
        onLog?.call('Failed to push: \${pushResult.stderr}');
      }
    } else {
      onLog?.call('GitHub workflow already exists.');
    }
  }

  static Future<bool> isGhInstalled() async {
    return File(Downloader.ghPath).existsSync();
  }

  static Future<void> dispatchWorkflow({bool isRelease = false, Function(String)? onLog}) async {
    final buildType = isRelease ? 'release' : 'debug';
    onLog?.call('Dispatching workflow (type: \$buildType)...');
    final process = await Process.start(
      Downloader.ghPath,
      ['workflow', 'run', workflowFileName, '-f', 'build_type=\$buildType'],
      mode: ProcessStartMode.inheritStdio, // In GUI, we might want to capture stdout
    );
    final exitCode = await process.exitCode;
    if (exitCode != 0) {
      throw Exception('Failed to dispatch workflow.');
    }
  }

  static Future<void> waitForRunCompletion({Function(String)? onLog}) async {
    onLog?.call('Waiting for workflow run to start...');
    // Give GitHub Actions a moment to register the run
    await Future.delayed(Duration(seconds: 5));

    // Get the latest run ID for this workflow
    final result = await Process.run(Downloader.ghPath, [
      'run', 'list',
      '--workflow', workflowFileName,
      '--limit', '1',
      '--json', 'databaseId'
    ]);

    if (result.exitCode != 0) {
      throw Exception('Failed to get run ID: \${result.stderr}');
    }

    final List<dynamic> runs = jsonDecode(result.stdout);
    if (runs.isEmpty) {
      throw Exception('No runs found for workflow \$workflowFileName.');
    }
    final runId = runs[0]['databaseId'].toString();

    onLog?.call('Watching run \$runId...');
    final watchProcess = await Process.start(
      Downloader.ghPath,
      ['run', 'watch', runId],
      // Let's capture stdout for the GUI instead of inheritStdio
    );
    
    watchProcess.stdout.transform(utf8.decoder).listen((data) {
      onLog?.call(data.trim());
    });
    
    final watchExitCode = await watchProcess.exitCode;
    if (watchExitCode != 0) {
      throw Exception('Workflow run failed or was cancelled.');
    }
  }

  static Future<void> downloadArtifact(String outputDir) async {
    print('Downloading artifact...');
    final result = await Process.run(Downloader.ghPath, [
      'run', 'list',
      '--workflow', workflowFileName,
      '--limit', '1',
      '--json', 'databaseId'
    ]);
    
    final List<dynamic> runs = jsonDecode(result.stdout);
    final runId = runs[0]['databaseId'].toString();

    final downloadProcess = await Process.start(
      Downloader.ghPath,
      ['run', 'download', runId, '--name', 'runner-app', '--dir', outputDir],
      mode: ProcessStartMode.inheritStdio,
    );
    
    final exitCode = await downloadProcess.exitCode;
    if (exitCode != 0) {
      throw Exception('Failed to download artifact.');
    }
  }
}
