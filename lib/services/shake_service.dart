import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

/// Monitors accelerometer sensors to detect vigorous panic shake gestures.
class ShakeService {
  StreamSubscription<UserAccelerometerEvent>? _subscription;
  
  // Debounce tracking
  final List<int> _shakeTimestamps = [];
  static const int _shakeWindowMs = 1500; // 1.5 second detection window
  static const int _requiredShakeCount = 3; // 3 distinct spikes required

  /// Starts listening to accelerometer sensor events
  void startListening({
    required double sensitivityThreshold,
    required Function() onShakeDetected,
  }) {
    stopListening(); // Ensure clean listener state

    _subscription = userAccelerometerEventStream().listen((UserAccelerometerEvent event) {
      // Calculate 3D acceleration vector magnitude excluding gravity
      final double acceleration = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );

      if (acceleration > sensitivityThreshold) {
        final now = DateTime.now().millisecondsSinceEpoch;
        
        // Remove timestamps outside our rolling window
        _shakeTimestamps.removeWhere((timestamp) => now - timestamp > _shakeWindowMs);
        _shakeTimestamps.add(now);

        if (_shakeTimestamps.length >= _requiredShakeCount) {
          _shakeTimestamps.clear(); // Reset to prevent double triggers
          onShakeDetected();
        }
      }
    });
  }

  /// Cancels sensor stream subscription to conserve battery
  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
    _shakeTimestamps.clear();
  }
}
