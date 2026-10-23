import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../models/walk_record_model.dart';

class StatusBadge extends StatelessWidget {
  final WalkStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    String label;

    switch (status) {
      case WalkStatus.active:
        badgeColor = AppTheme.electricLime;
        label = 'ACTIVE';
        break;
      case WalkStatus.completed:
        badgeColor = AppTheme.electricLime;
        label = 'COMPLETED';
        break;
      case WalkStatus.warning:
        badgeColor = AppTheme.warmAmber;
        label = 'WARNING';
        break;
      case WalkStatus.expired:
        badgeColor = AppTheme.warmAmber;
        label = 'EXPIRED';
        break;
      case WalkStatus.panic:
        badgeColor = AppTheme.vividCrimson;
        label = 'PANIC';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: badgeColor.withValues(alpha: 0.5), width: 1),
      ),
      child: Text(
        label,
        style: GoogleFonts.spaceMono(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: badgeColor,
        ),
      ),
    );
  }
}
