/// Application-wide constants
class AppConstants {
  AppConstants._();

  // Camera constants
  static const double minZoom = 0.5;
  static const double maxZoom = 10.0;
  static const double defaultZoom = 1.0;
  static const List<double> zoomPresets = [0.5, 1.0, 2.0, 5.0];

  // Focus indicator constants
  static const Duration focusIndicatorDuration = Duration(seconds: 2);
  static const double focusIndicatorSize = 80.0;

  // Sync constants
  static const int maxRetryCount = 5;
  static const Duration initialBackoffDuration = Duration(seconds: 2);
  static const int backoffMultiplier = 2;

  // WorkManager task names
  static const String syncTaskName = 'image_sync_task';
  static const String connectivityTaskName = 'connectivity_check_task';

  // Image capture constants
  static const String imageDirectory = 'captured_images';
  static const String imageExtension = '.jpg';
  static const int imageQuality = 95;

  // UI constants
  static const double captureButtonSize = 70.0;
  static const double zoomButtonSize = 50.0;
  static const Duration shutterAnimationDuration = Duration(milliseconds: 150);
}
