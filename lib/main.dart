import 'package:flutter/material.dart';
import 'injection_container.dart' as di;
import 'app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const ResumeApp());
}
