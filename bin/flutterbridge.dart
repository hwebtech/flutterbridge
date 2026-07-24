import 'dart:io';
import 'package:args/command_runner.dart';

import 'package:flutterbridge/cli/doctor.dart';
import 'package:flutterbridge/cli/auth_devices.dart';
import 'package:flutterbridge/cli/build.dart';
import 'package:flutterbridge/cli/install.dart';
import 'package:flutterbridge/cli/run_cmd.dart';
import 'package:flutterbridge/cli/testflight.dart';

void main(List<String> arguments) async {
  final runner = CommandRunner('flutterbridge', 'Build, sign and deploy Flutter iOS apps from Windows.');

  runner.addCommand(DoctorCommand());
  runner.addCommand(LoginCommand());
  runner.addCommand(DevicesCommand());
  runner.addCommand(BuildCommand());
  runner.addCommand(InstallCommand());
  runner.addCommand(RunCommand());
  runner.addCommand(TestFlightCommand());

  try {
    await runner.run(arguments);

  } catch (e) {
    stderr.writeln(e);
    exit(1);
  }
}
