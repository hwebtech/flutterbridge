import 'dart:io';
import 'package:path/path.dart' as p;

class FlutterProject {
  static bool isFlutterProject(String directory) {
    final pubspecFile = File(p.join(directory, 'pubspec.yaml'));
    if (!pubspecFile.existsSync()) {
      return false;
    }
    
    // Check if it has an ios folder
    final iosDir = Directory(p.join(directory, 'ios'));
    if (!iosDir.existsSync()) {
      return false;
    }

    // Read pubspec.yaml to see if it depends on flutter
    final content = pubspecFile.readAsStringSync();
    if (!content.contains('sdk: flutter') && !content.contains('flutter:')) {
      return false;
    }

    return true;
  }
}
