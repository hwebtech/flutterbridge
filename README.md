# FlutterBridge 🌉

**Build, sign, and deploy Flutter iOS apps from Windows—no local Mac required.**

FlutterBridge is a fast, secure CLI tool that acts as an elegant orchestrator for compiling Flutter iOS apps via GitHub Actions, and deploying them locally to your iPhone using established tools.

## ✨ Features
* **No Local Mac Required**: Offloads compilation to GitHub Actions macOS runners.
* **Seamless Local Installation**: Uses `xtool` to handle Apple Developer Authentication, provisioning profile generation, and on-the-fly Mach-O codesigning.
* **Native Hot Reload**: Automatically proxies the Dart VM Service using `go-ios`, allowing you to use `flutter attach` directly from Windows!
* **TestFlight Support**: Scaffolds GitHub workflows to build and upload IPAs directly to App Store Connect.
* **Build Caching**: Heavily caches CocoaPods and Pub dependencies in GitHub Actions for blazing-fast subsequent builds.

## 🚀 Prerequisites

To use FlutterBridge, you ONLY need:
1. **[Flutter](https://flutter.dev/docs/get-started/install/windows)**
2. **VS Code**

*(That's it! The FlutterBridge VS Code Extension handles everything else automatically.)*

---

## 📦 Installation

FlutterBridge is distributed as a VS Code Extension.

1. Download the latest `flutterbridge-1.0.0.vsix` file from the [Releases](#) page.
2. Open VS Code.
3. Go to the **Extensions** tab (`Ctrl+Shift+X`).
4. Click the `...` menu in the top right and select **Install from VSIX...**.
5. Select the downloaded `flutterbridge-1.0.0.vsix` file.

Once installed, the extension will automatically install the FlutterBridge Dart CLI, GitHub CLI, and iOS build tools in the background the first time you use it!

---

## 🛠️ Usage

Navigate to your Flutter project directory and run:

### 1. Check your environment
Ensure all prerequisites are installed and detected:
```bash
flutterbridge doctor
```

### 2. Log in to Apple Developer
Authenticate with your Apple ID (required for signing):
```bash
flutterbridge login
```

### 3. Deploy & Hot Reload (The Magic Command)
Push your code, build it in the cloud, download the artifact, sign it, install it, and attach for Hot Reload—all in one command:
```bash
flutterbridge run
```

### 4. Release Builds
Want to test release performance on your device?
```bash
flutterbridge build --release
flutterbridge install
```

### 5. Upload to TestFlight
Generate the GitHub workflow template for App Store Connect distribution:
```bash
flutterbridge testflight
```

---

## 🏗️ How it Works (Under the Hood)
FlutterBridge does not re-invent the wheel. It is an orchestrator designed to be "Simple, Better, Faster, and Secure":
- **Compilation**: Generates `.github/workflows/flutterbridge.yml` and uses the `gh` CLI to trigger remote builds and pull down the unsigned `.app.zip`.
- **Deployment**: Wraps `xtool install`, which automatically communicates with Apple APIs to generate Ad-Hoc provisioning profiles and resign the Mach-O binary locally.
- **Hot Reload**: Wraps `go-ios syslog` to scrape the Dart VM URL, then uses `go-ios forward` to proxy the TCP port over USB, finally running `flutter attach`.

## 📄 License
MIT License
