import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../models/walk_record_model.dart';
import '../providers/contacts_provider.dart';
import '../providers/walk_provider.dart';
import '../widgets/electric_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _durationMinutes = 15;

  @override
  Widget build(BuildContext context) {
    final walkProvider = Provider.of<WalkProvider>(context);
    final contactsProvider = Provider.of<ContactsProvider>(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (walkProvider.hasActiveWalk && walkProvider.activeWalk?.status != WalkStatus.panic && walkProvider.activeWalk?.status != WalkStatus.expired) {
        Navigator.pushReplacementNamed(context, '/active-walk');
      } else if (walkProvider.activeWalk?.status == WalkStatus.panic) {
        Navigator.pushReplacementNamed(context, '/panic');
      }
    });

    return Scaffold(
      backgroundColor: AppTheme.pitchBlack,
      appBar: AppBar(
        backgroundColor: AppTheme.pitchBlack,
        elevation: 0,
        title: Text(
          'UFIKILE',
          style: GoogleFonts.spaceMono(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: AppTheme.electricLime,
            letterSpacing: 2.0,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shield_outlined, color: Colors.white),
            onPressed: () => Navigator.pushNamed(context, '/contacts'),
          ),
          IconButton(
            icon: const Icon(Icons.history_rounded, color: Colors.white),
            onPressed: () => Navigator.pushNamed(context, '/history'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Spacer(),
            Text(
              'SET SAFETY TIMER',
              style: GoogleFonts.spaceMono(
                color: AppTheme.mediumGrey,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '${_durationMinutes.toInt()} MIN',
              style: AppTheme.timerTextStyle,
            ),
            const SizedBox(height: 16),
            SliderTheme(
              data: SliderThemeData(
                activeTrackColor: AppTheme.electricLime,
                inactiveTrackColor: AppTheme.mediumGrey.withValues(alpha: 0.3),
                thumbColor: AppTheme.electricLime,
                overlayColor: AppTheme.electricLime.withValues(alpha: 0.2),
                trackHeight: 8.0,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 16.0),
              ),
              child: Slider(
                value: _durationMinutes,
                min: 5,
                max: 120,
                divisions: 23,
                onChanged: (value) {
                  setState(() {
                    _durationMinutes = value;
                  });
                },
              ),
            ),
            const Spacer(),
            if (contactsProvider.allPhoneNumbers.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: AppTheme.warmAmber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.warmAmber.withValues(alpha: 0.5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppTheme.warmAmber),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No emergency contacts saved. Add contacts to enable SMS alerts.',
                        style: GoogleFonts.inter(
                          color: AppTheme.warmAmber,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            SizedBox(
              width: double.infinity,
              child: ElectricButton(
                text: 'START WALK',
                icon: Icons.directions_walk_rounded,
                onPressed: () {
                  if (contactsProvider.allPhoneNumbers.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please add an emergency contact first.')),
                    );
                    Navigator.pushNamed(context, '/contacts');
                    return;
                  }
                  walkProvider.startWalk('Unknown Destination', _durationMinutes.toInt());
                  Navigator.pushReplacementNamed(context, '/active-walk');
                },
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}
