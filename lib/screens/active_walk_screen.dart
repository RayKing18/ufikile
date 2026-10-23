import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../models/walk_record_model.dart';
import '../providers/walk_provider.dart';
import '../widgets/circular_timer_widget.dart';
import '../widgets/electric_button.dart';

class ActiveWalkScreen extends StatelessWidget {
  const ActiveWalkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final walkProvider = Provider.of<WalkProvider>(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (walkProvider.isGracePeriod && ModalRoute.of(context)?.settings.name != '/warning') {
        Navigator.pushReplacementNamed(context, '/warning');
      } else if (walkProvider.activeWalk?.status == WalkStatus.panic && ModalRoute.of(context)?.settings.name != '/panic') {
        Navigator.pushReplacementNamed(context, '/panic');
      } else if (!walkProvider.hasActiveWalk) {
        Navigator.pushReplacementNamed(context, '/');
      }
    });

    return Scaffold(
      backgroundColor: AppTheme.pitchBlack,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'WALK IN PROGRESS',
                style: GoogleFonts.spaceMono(
                  color: AppTheme.electricLime,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.0,
                ),
              ),
              CircularTimerWidget(
                remainingSeconds: walkProvider.remainingSeconds,
                totalSeconds: walkProvider.activeWalk?.plannedDuration.inSeconds ?? 1,
              ),
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElectricButton(
                      text: 'CHECK IN SAFE',
                      icon: Icons.check_circle_outline_rounded,
                      backgroundColor: AppTheme.electricLime,
                      textColor: AppTheme.pitchBlack,
                      onPressed: () {
                        walkProvider.checkInSafe();
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElectricButton(
                          text: '+5 MIN',
                          icon: Icons.add_alarm_rounded,
                          backgroundColor: AppTheme.deepCharcoal,
                          textColor: Colors.white,
                          onPressed: () => walkProvider.extendWalk(5),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElectricButton(
                          text: 'CANCEL',
                          icon: Icons.close_rounded,
                          backgroundColor: AppTheme.deepCharcoal,
                          textColor: AppTheme.mediumGrey,
                          onPressed: () => walkProvider.cancelWalk(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
