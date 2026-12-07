import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/job_feed_screen.dart';
import 'services/job_api_service.dart';
import 'state/job_feed_controller.dart';

void main() {
  runApp(const BeepJobFeedApp());
}

/// Root widget for the Beep Fresher Job Feed application.
class BeepJobFeedApp extends StatefulWidget {
  const BeepJobFeedApp({
    super.key,
    this.controller,
  });

  /// Optional externally managed controller (primarily for testing).
  final JobFeedController? controller;

  @override
  State<BeepJobFeedApp> createState() => _BeepJobFeedAppState();
}

class _BeepJobFeedAppState extends State<BeepJobFeedApp> {
  late final JobFeedController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ??
        JobFeedController(apiService: JobApiService());
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beep Jobs',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: JobFeedScreen(controller: _controller),
    );
  }
}
