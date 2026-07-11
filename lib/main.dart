import 'package:flutter/material.dart';
import 'package:funet/app/app.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

void main() {
  VoicePipelineLog.appStart();
  try {
    WidgetsFlutterBinding.ensureInitialized();
  } catch (error) {
    VoicePipelineLog.jarvisError('WidgetsFlutterBinding: $error');
  }
  VoicePipelineLog.runApp();
  runApp(const FunetApp());
}
