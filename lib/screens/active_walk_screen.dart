import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../providers/walk_provider.dart';
import '../providers/contacts_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/electric_button.dart';

class ActiveWalkScreen extends StatelessWidget {
  const ActiveWalkScreen({super.key});

  String _formatTime(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return "$mins:$secs";
  }

  @override
  Widget build(BuildContext context) {
    final walkProvider = Provider.of<WalkProvider>(context);
    final contactsProvider = Provider.of<ContactsProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);

    if (!walkProvider.hasActiveWalk) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/');
      });
    }

    return Scaffold(
      backgroundColor: AppTheme.pitchBlack,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                children: [
                  const SizedBox(height: 20),
                  Text(
                    "WALK IN PROGRESS",
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.electricLime,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Offline GPS location monitoring active.",
                    style: GoogleFonts.inter(fontSize: 13, color: AppTheme.mediumGrey),
                  ),
                ],
              ),
              Center(
                child: Text(
                  _formatTime(walkProvider.remainingSeconds),
                  style: GoogleFonts.spaceMono(
                    fontSize: 72,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Column(
                children: [
                  ElectricButton(
                    text: "I HAVE ARRIVED SAFELY",
                    icon: Icons.check_circle_outline,
                    backgroundColor: AppTheme.electricLime,
                    textColor: AppTheme.pitchBlack,
                    onPressed: () {
                      walkProvider.checkInSafe(
                        userName: settingsProvider.userName,
                        contacts: contactsProvider.contacts,
                      );
                      Navigator.pushReplacementNamed(context, '/');
                    },
                  ),
                  const SizedBox(height: 12),
                  ElectricButton(
                    text: "+5 MINUTES EXTENSION",
                    icon: Icons.add_alarm,
                    backgroundColor: AppTheme.deepCharcoal,
                    textColor: AppTheme.electricLime,
                    onPressed: () => walkProvider.extendWalk(5),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      walkProvider.cancelWalk();
                      Navigator.pushReplacementNamed(context, '/');
                    },
                    child: Text(
                      "Cancel Walk",
                      style: GoogleFonts.inter(color: AppTheme.mediumGrey),
                    ),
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
