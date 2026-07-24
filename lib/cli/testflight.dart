import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

class TestFlightCommand extends Command {
  @override
  final name = 'testflight';
  
  @override
  final description = 'Generate a GitHub Actions workflow for TestFlight uploads.';

  static const String workflowFileName = 'flutterbridge-testflight.yml';
  static const String workflowContent = '''
name: FlutterBridge TestFlight

on:
  workflow_dispatch:

jobs:
  build_and_upload:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Install Apple Certificate
        uses: apple-actions/import-codesign-certs@v2
        with:
          p12-file-base64: \${{ secrets.BUILD_CERTIFICATE_BASE64 }}
          p12-password: \${{ secrets.P12_PASSWORD }}
          
      - name: Install Provisioning Profile
        uses: apple-actions/download-provisioning-profiles@v1
        with:
          bundle-id: 'com.example.app' # TODO: Change this to your Bundle ID
          profile-type: 'IOS_APP_STORE'
          issuer-id: \${{ secrets.APPSTORE_ISSUER_ID }}
          api-key-id: \${{ secrets.APPSTORE_KEY_ID }}
          api-private-key: \${{ secrets.APPSTORE_PRIVATE_KEY }}
          
      - name: Set up Flutter
        uses: subosito/flutter-action@v2
        with:
          channel: 'stable'
          
      - name: Install Dependencies
        run: flutter pub get
        
      - name: Build IPA
        run: flutter build ipa --release --export-options-plist=ios/ExportOptions.plist
        
      - name: Upload to TestFlight
        run: |
          xcrun altool --upload-app -f build/ios/ipa/*.ipa \\
            -t ios \\
            --apiKey "\${{ secrets.APPSTORE_KEY_ID }}" \\
            --apiIssuer "\${{ secrets.APPSTORE_ISSUER_ID }}"
''';

  @override
  void run() async {
    final dir = Directory.current.path;
    final workflowDir = Directory(p.join(dir, '.github', 'workflows'));
    
    if (!workflowDir.existsSync()) {
      workflowDir.createSync(recursive: true);
    }
    
    final workflowFile = File(p.join(workflowDir.path, workflowFileName));
    if (!workflowFile.existsSync()) {
      workflowFile.writeAsStringSync(workflowContent);
      print('Created TestFlight workflow at .github/workflows/\$workflowFileName');
      print('\\n[!] IMPORTANT [!]');
      print('To use this workflow, you must set the following GitHub Secrets:');
      print(' - BUILD_CERTIFICATE_BASE64 (Your Distribution .p12 certificate in base64)');
      print(' - P12_PASSWORD (Password for the .p12 certificate)');
      print(' - APPSTORE_ISSUER_ID (App Store Connect API Issuer ID)');
      print(' - APPSTORE_KEY_ID (App Store Connect API Key ID)');
      print(' - APPSTORE_PRIVATE_KEY (App Store Connect API .p8 private key)');
      print('\\nYou must also configure ios/ExportOptions.plist for the build ipa command.');
    } else {
      print('TestFlight workflow already exists at .github/workflows/\$workflowFileName');
    }
  }
}
