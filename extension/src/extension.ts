import * as vscode from 'vscode';
import * as child_process from 'child_process';
import * as path from 'path';

let flutterBridgeTerminal: vscode.Terminal | undefined;

export function activate(context: vscode.ExtensionContext) {
    console.log('FlutterBridge extension is now active!');

    // Create Status Bar Item
    const statusBarItem = vscode.window.createStatusBarItem(vscode.StatusBarAlignment.Right, 100);
    statusBarItem.text = "$(device-mobile) Deploy to iPhone";
    statusBarItem.tooltip = "Build, sign, and deploy iOS app to connected iPhone via FlutterBridge";
    statusBarItem.command = 'flutterbridge.run';
    statusBarItem.show();
    context.subscriptions.push(statusBarItem);

    // Register Command
    let disposable = vscode.commands.registerCommand('flutterbridge.run', async () => {
        if (!vscode.workspace.workspaceFolders || vscode.workspace.workspaceFolders.length === 0) {
            vscode.window.showErrorMessage('Please open a Flutter project to use FlutterBridge.');
            return;
        }

        const workspaceRoot = vscode.workspace.workspaceFolders[0].uri.fsPath;

        // Auto-install Dart engine if missing
        const isInstalled = await ensureFlutterBridgeInstalled(workspaceRoot, context);
        if (!isInstalled) return;

        // Ensure we only have one FlutterBridge terminal
        if (!flutterBridgeTerminal || flutterBridgeTerminal.exitStatus !== undefined) {
            flutterBridgeTerminal = vscode.window.createTerminal("FlutterBridge");
        }
        
        flutterBridgeTerminal.show(true);

        // Run the Dart CLI in the terminal
        // Assuming the user has installed the CLI via dart pub global activate
        flutterBridgeTerminal.sendText('flutterbridge run');

        // Note: To automatically attach the debugger, we would use child_process instead of terminal,
        // or set up a VS Code task with a problem matcher.
        // For this version, we will use the terminal so the user sees the logs, 
        // and we will prompt them when it's time to attach.
        
        vscode.window.showInformationMessage('FlutterBridge is deploying to your iPhone. Watch the terminal for progress!');
        
        // Auto-detect debugger port using a background process
        detectAndAttachDebugger(workspaceRoot);
    });

    context.subscriptions.push(disposable);
}

function detectAndAttachDebugger(workspaceRoot: string) {
    // Start the Dart orchestrator process directly via dart pub global run
    // This bypasses the need for the user's PATH to contain the pub cache
    const process = child_process.spawn('dart', ['pub', 'global', 'run', 'flutterbridge', 'run'], { cwd: workspaceRoot });
    
    process.stdout.on('data', (data: any) => {
        const text = data.toString();
        // Look for our success message with the port
        const match = text.match(/http:\/\/127\.0\.0\.1:(\d+)\//);
        if (match && match.length > 1) {
            const port = parseInt(match[1], 10);
            vscode.window.showInformationMessage(`Hot Reload Proxy detected on port ${port}. Attaching debugger...`);
            
            // Attach the native VS Code Flutter Debugger
            vscode.debug.startDebugging(vscode.workspace.workspaceFolders![0], {
                name: "FlutterBridge: Hot Reload",
                type: "dart",
                request: "attach",
                deviceId: "flutterbridge",
                observatoryUri: `http://127.0.0.1:${port}/`
            });
            
            // Once attached, kill this watcher process since the terminal handles the UI
            process.kill();
        }
    });

    process.on('error', (err: any) => {
        console.error('Failed to start flutterbridge watcher:', err);
    });
}

async function ensureFlutterBridgeInstalled(workspaceRoot: string, context: vscode.ExtensionContext): Promise<boolean> {
    return vscode.window.withProgress({
        location: vscode.ProgressLocation.Notification,
        title: "Checking FlutterBridge Core...",
        cancellable: false
    }, async (progress) => {
        try {
            // Check if flutterbridge is already available via Dart
            child_process.execSync('dart pub global run flutterbridge --version');
            return true;
        } catch (e) {
            progress.report({ message: "Installing FlutterBridge Core..." });
            try {
                // Install directly from the GitHub repository!
                // This ensures it works universally regardless of where the extension is installed.
                try {
                    child_process.execSync('dart pub global activate --source git https://github.com/hwebtech/flutterbridge.git');
                } catch {
                    // Fallback to pub.dev for production (if it eventually gets published)
                    child_process.execSync('dart pub global activate flutterbridge');
                }
                
                // Verify installation
                child_process.execSync('dart pub global run flutterbridge --version');
                vscode.window.showInformationMessage("FlutterBridge Core installed successfully!");
                return true;
            } catch (installErr) {
                vscode.window.showErrorMessage("Failed to install FlutterBridge Core automatically. Please run 'dart pub global activate flutterbridge' manually.");
                return false;
            }
        }
    });
}

export function deactivate() {
    if (flutterBridgeTerminal) {
        flutterBridgeTerminal.dispose();
    }
}
