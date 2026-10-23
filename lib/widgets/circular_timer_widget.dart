import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class CircularTimerWidget extends StatelessWidget {
  final int remainingSeconds;
  final int totalSeconds;
  final bool isWarning;

  const CircularTimerWidget({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalSeconds > 0 ? remainingSeconds / totalSeconds : 0.0;
    final minutes = (remainingSeconds / 60).floor().toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
    final color = isWarning ? AppTheme.warmAmber : AppTheme.electricLime;

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 250,
          height: 250,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 8,
            backgroundColor: AppTheme.mediumGrey.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$minutes:$seconds',
              style: AppTheme.timerTextStyle,
            ),
            const SizedBox(height: 8),
            Text(
              isWarning ? 'GRACE PERIOD' : 'REMAINING',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
