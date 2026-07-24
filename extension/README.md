# FlutterBridge VS Code Extension

Build, sign, and deploy Flutter iOS apps from Windows seamlessly!

This extension provides a "Deploy to iPhone" button in your VS Code status bar. When clicked, it automatically:
1. Triggers a GitHub Actions macOS cloud build.
2. Downloads the compiled iOS app bundle.
3. Locally signs the app using Apple Developer credentials.
4. Installs the app to your connected iPhone via USB.
5. Automatically attaches the VS Code Flutter debugger for **Native Hot Reload**.

No local Mac required. No manual configuration.
