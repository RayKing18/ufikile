import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Monospaced countdown timer ring widget.
class CircularTimerWidget extends StatelessWidget {
  final int remainingSeconds;
  final int totalSeconds;
  final bool isGracePeriod;

  const CircularTimerWidget({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
    this.isGracePeriod = false,
  });

  String _formatTime(int seconds) {
    if (seconds <= 0) return "00:00";
    final minutes = seconds ~/ 60;
    final remainingSecs = seconds % 60;
    final hours = minutes ~/ 60;

    if (hours > 0) {
      final remainingMins = minutes % 60;
      return "${hours.toString().padLeft(2, '0')}:${remainingMins.toString().padLeft(2, '0')}:${remainingSecs.toString().padLeft(2, '0')}";
    }

    return "${minutes.toString().padLeft(2, '0')}:${remainingSecs.toString().padLeft(2, '0')}";
  }

  Color _getTimerColor() {
    if (isGracePeriod) return AppColors.vividCrimson;
    if (remainingSeconds <= 180) return AppColors.warmAmber; // < 3 mins
    return AppColors.electricLime;
  }

  @override
  Widget build(BuildContext context) {
    final timerColor = _getTimerColor();
    final double progress = totalSeconds > 0
        ? (remainingSeconds / totalSeconds).clamp(0.0, 1.0)
        : 0.0;

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Ring Track
          const SizedBox(
            width: 240,
            height: 240,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: 12,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.cardSurfaceLight,
              ),
            ),
          ),
          // Active Progress Ring
          SizedBox(
            width: 240,
            height: 240,
            child: CircularProgressIndicator(
              value: isGracePeriod ? 1.0 : progress,
              strokeWidth: 12,
              strokeCap: StrokeCap.round,
              valueColor: AlwaysStoppedAnimation<Color>(timerColor),
            ),
          ),
          // Center Text Layout
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isGracePeriod ? "GRACE PERIOD" : "TIME REMAINING",
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _formatTime(remainingSeconds),
                style: AppTheme.timerTextStyle(
                  fontSize: remainingSeconds >= 3600 ? 32 : 42,
                  color: timerColor,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: timerColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isGracePeriod ? "CHECK IN NOW" : "GPS ACTIVE",
                    style: TextStyle(
                      color: timerColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
