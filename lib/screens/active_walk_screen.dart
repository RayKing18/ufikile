import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/walk_provider.dart';
import '../providers/contacts_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/circular_timer_widget.dart';
import '../widgets/electric_button.dart';

/// Active safety walk monitoring screen.
/// Displays live monospaced countdown timer, destination details,
/// check-in actions, duration extension presets, and panic trigger.
class ActiveWalkScreen extends StatefulWidget {
  const ActiveWalkScreen({super.key});

  @override
  State<ActiveWalkScreen> createState() => _ActiveWalkScreenState();
}

class _ActiveWalkScreenState extends State<ActiveWalkScreen> {
  @override
  Widget build(BuildContext context) {
    final walkProvider = context.watch<WalkProvider>();
    final contactsProvider = context.watch<ContactsProvider>();
    final settingsProvider = context.watch<SettingsProvider>();

    // Safely redirect to warning screen if grace period triggers
    if (walkProvider.isGracePeriod) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/warning');
        }
      });
    }

    final activeWalk = walkProvider.activeWalk;

    if (activeWalk == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("ACTIVE WALK")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_outline, color: AppColors.electricLime, size: 64),
              const SizedBox(height: 16),
              const Text(
                "No active walk in progress",
                style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 200,
                child: ElectricButton(
                  label: "RETURN HOME",
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final totalSeconds = activeWalk.expectedDurationMinutes * 60;
    final remainingSeconds = walkProvider.remainingSeconds;

    return Scaffold(
      appBar: AppBar(
        title: const Text("SAFETY WALK IN PROGRESS"),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.textSecondary),
            onPressed: () => _showCancelDialog(context, walkProvider),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              // Circular Monospaced Timer Ring
              CircularTimerWidget(
                remainingSeconds: remainingSeconds,
                totalSeconds: totalSeconds,
                isGracePeriod: walkProvider.isGracePeriod,
              ),
              const SizedBox(height: 28),

              // Destination & Location Details Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.deepCharcoal,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderOutline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.near_me_outlined, color: AppColors.electricLime, size: 18),
                        SizedBox(width: 8),
                        Text(
                          "DESTINATION",
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      activeWalk.destination,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (activeWalk.startAddress != null) ...[
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.my_location, color: AppColors.textMuted, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Start: ${activeWalk.startAddress}",
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Duration Extension Preset Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: AppColors.borderOutline),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      icon: const Icon(Icons.add_alarm, color: AppColors.electricLime, size: 18),
                      label: const Text("+5 MINS", style: TextStyle(color: AppColors.electricLime, fontWeight: FontWeight.bold)),
                      onPressed: () => walkProvider.extendWalk(5),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: AppColors.borderOutline),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      icon: const Icon(Icons.add_alarm, color: AppColors.electricLime, size: 18),
                      label: const Text("+15 MINS", style: TextStyle(color: AppColors.electricLime, fontWeight: FontWeight.bold)),
                      onPressed: () => walkProvider.extendWalk(15),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Primary Action: "I'M SAFE" Check-In Button
              ElectricButton(
                label: "I'M SAFE (CHECK IN)",
                icon: Icons.check_circle_outline,
                variant: ButtonVariant.primary,
                onPressed: () async {
                  await walkProvider.checkInSafe();
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                },
              ),
              const SizedBox(height: 16),

              // Immediate Emergency SOS Trigger
              ElectricButton(
                label: "TRIGGER EMERGENCY SOS",
                icon: Icons.emergency,
                variant: ButtonVariant.danger,
                onPressed: () {
                  final numbers = contactsProvider.allPhoneNumbers;
                  walkProvider.triggerPanic(
                    recipientNumbers: numbers,
                    settings: settingsProvider.settings,
                  );
                  Navigator.pushReplacementNamed(context, '/panic');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCancelDialog(BuildContext context, WalkProvider walkProvider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.deepCharcoal,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderOutline),
        ),
        title: const Text("Cancel Safety Walk?", style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          "Canceling will end this session without notifying emergency contacts.",
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("KEEP WALKING", style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.vividCrimson,
              foregroundColor: AppColors.textPrimary,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await walkProvider.cancelWalk();
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text("CANCEL SESSION"),
          ),
        ],
      ),
    );
  }
}
