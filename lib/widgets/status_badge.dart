import 'package:flutter/material.dart';
import '../models/walk_record_model.dart';
import '../core/theme/app_theme.dart';

/// Compact visual indicator pill tag for WalkStatus states.
class StatusBadge extends StatelessWidget {
  final WalkStatus status;

  const StatusBadge({super.key, required this.status});

  Color _getBadgeColor() {
    switch (status) {
      case WalkStatus.active:
        return AppColors.electricLime;
      case WalkStatus.completed:
        return AppColors.electricLime;
      case WalkStatus.canceled:
        return AppColors.textMuted;
      case WalkStatus.timedOut:
        return AppColors.warmAmber;
      case WalkStatus.panicTriggered:
        return AppColors.vividCrimson;
    }
  }

  String _getLabel() {
    switch (status) {
      case WalkStatus.active:
        return "ACTIVE";
      case WalkStatus.completed:
        return "SAFE";
      case WalkStatus.canceled:
        return "CANCELED";
      case WalkStatus.timedOut:
        return "TIMED OUT";
      case WalkStatus.panicTriggered:
        return "PANIC";
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getBadgeColor();
    final label = _getLabel();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
