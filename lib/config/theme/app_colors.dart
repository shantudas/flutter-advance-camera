import 'package:flutter/material.dart';

/// App color constants
class AppColors {
  AppColors._();

  static const Color primary = Colors.yellow;
  static const Color secondary = Colors.amber;
  static const Color error = Colors.red;
  static const Color success = Colors.green;
  static const Color warning = Colors.orange;

  // Camera UI colors
  static const Color cameraOverlay = Colors.black54;
  static const Color focusIndicator = Colors.yellow;
  static const Color captureButton = Colors.white;

  // Status colors
  static const Color pendingColor = Colors.orange;
  static const Color uploadingColor = Colors.blue;
  static const Color uploadedColor = Colors.green;
  static const Color failedColor = Colors.red;
  static const Color permanentlyFailedColor = Colors.deepOrange;

  // Legacy names (for backward compatibility)
  static const Color pending = Colors.orange;
  static const Color uploading = Colors.blue;
  static const Color uploaded = Colors.green;
  static const Color failed = Colors.red;
  static const Color permanentlyFailed = Colors.deepOrange;
}
