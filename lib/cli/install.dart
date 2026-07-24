import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;
import 'package:archive/archive_io.dart';
import '../xtool/xtool.dart';

class InstallCommand extends Command {
  @override
  final name = 'install';
  
  @override
  final description = 'Sign and install the downloaded Flutter app via xtool.';

  @override
  void run() async {
    await installLogic();
  }

  static Future<void> installLogic() async {
    final artifactDir = Directory(p.join('build', 'ios_unsigned'));
    final zipFile = File(p.join(artifactDir.path, 'Runner.app.zip'));
    
    if (!zipFile.existsSync()) {
      print('Error: Could not find Runner.app.zip at \${zipFile.path}. Did you run `flutterbridge build`?');
      exit(1);
    }

    print('Extracting Runner.app.zip...');
    final bytes = zipFile.readAsBytesSync();
    final archive = ZipDecoder().decodeBytes(bytes);
    
    final extractPath = p.join(artifactDir.path, 'extracted');
    extractArchiveToDisk(archive, extractPath);

    final appPath = p.join(extractPath, 'Runner.app');
    if (!Directory(appPath).existsSync()) {
      print('Error: Extraction failed, could not find Runner.app at \$appPath');
      exit(1);
    }

    print('Installing to device using xtool...');
    try {
      await XTool.install(appPath);
      print('App successfully installed and launched!');
    } catch (e) {
      print('Installation failed: \$e');
      exit(1);
    }
  }
}
