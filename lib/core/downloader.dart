import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:http/http.dart' as http;
import 'package:archive/archive_io.dart';

class Downloader {
  static const String xtoolUrl = 'https://github.com/xtool-org/xtool/releases/download/v1.0.0/xtool-windows-amd64.zip';
  static const String goIosUrl = 'https://github.com/danielpaulus/go-ios/releases/download/v1.0.124/go-ios-windows.zip';
  static const String ghUrl = 'https://github.com/cli/cli/releases/download/v2.53.0/gh_2.53.0_windows_amd64.zip';

  static Directory get cacheDir {
    final home = Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'] ?? '';
    final dir = Directory(p.join(home, '.flutterbridge', 'bin'));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
  }

  static String get xtoolPath => p.join(cacheDir.path, 'xtool.exe');
  static String get goIosPath => p.join(cacheDir.path, 'ios.exe');
  static String get ghPath => p.join(cacheDir.path, 'gh.exe');

  static Future<void> ensureDependencies() async {
    print('Checking for dependencies...');
    
    if (!File(xtoolPath).existsSync()) {
      print('xtool not found. Downloading...');
      await _downloadAndExtract(xtoolUrl, 'xtool.exe');
    }
    
    if (!File(goIosPath).existsSync()) {
      print('go-ios not found. Downloading...');
      await _downloadAndExtract(goIosUrl, 'ios.exe'); 
    }

    if (!File(ghPath).existsSync()) {
      print('GitHub CLI (gh) not found. Downloading...');
      await _downloadAndExtract(ghUrl, 'gh.exe'); 
    }
    
    print('All dependencies are ready!');
  }

  static Future<void> _downloadAndExtract(String url, String targetExecutableName) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) {
      throw Exception('Failed to download dependency from \$url');
    }

    // Save zip to temp
    final tempZip = File(p.join(cacheDir.path, 'temp.zip'));
    await tempZip.writeAsBytes(response.bodyBytes);

    // Extract
    final bytes = tempZip.readAsBytesSync();
    final archive = ZipDecoder().decodeBytes(bytes);

    for (final file in archive) {
      final filename = file.name;
      if (file.isFile && filename.endsWith(targetExecutableName)) {
        final data = file.content as List<int>;
        final outFile = File(p.join(cacheDir.path, targetExecutableName));
        await outFile.create(recursive: true);
        await outFile.writeAsBytes(data);
      }
    }
    
    // Clean up
    if (tempZip.existsSync()) {
      tempZip.deleteSync();
    }
  }
}
