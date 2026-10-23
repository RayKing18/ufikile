import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

/// Monitors device hardware accelerometer streams for emergency shake gestures.
class ShakeService {
  static const double _shakeThresholdG = 2.7; // G-force threshold (~26 m/s²)
  static const int _minShakeIntervalMs = 1200;

  StreamSubscription<UserAccelerometerEvent>? _subscription;
  DateTime _lastShakeTimestamp = DateTime.fromMillisecondsSinceEpoch(0);

  /// Starts listening for hardware shake events.
  void startListening(void Function() onShake) {
    stopListening();
    _subscription = userAccelerometerEventStream().listen((UserAccelerometerEvent event) {
      final double gX = event.x / 9.80665;
      final double gY = event.y / 9.80665;
      final double gZ = event.z / 9.80665;

      final double gForce = sqrt(gX * gX + gY * gY + gZ * gZ);

      if (gForce > _shakeThresholdG) {
        final now = DateTime.now();
        if (now.difference(_lastShakeTimestamp).inMilliseconds > _minShakeIntervalMs) {
          _lastShakeTimestamp = now;
          onShake();
        }
      }
    });
  }

  /// Cancels accelerometer sensor stream subscription.
  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
  }
}
