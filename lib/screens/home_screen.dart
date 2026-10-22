import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/walk_provider.dart';
import '../providers/contacts_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/electric_button.dart';

/// Main dashboard allowing users to select commute durations, configure destinations,
/// view GPS status, and trigger emergency actions.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _destinationController = TextEditingController();
  int _selectedDurationMinutes = 15;
  final List<int> _durationPresets = [5, 10, 15, 20, 30, 45, 60];
  bool _isStartingWalk = false;

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _handleStartWalk() async {
    final walkProvider = context.read<WalkProvider>();
    final destination = _destinationController.text.trim();

    if (destination.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter your destination (e.g. Walking home from taxi rank)"),
          backgroundColor: AppColors.warmAmber,
        ),
      );
      return;
    }

    setState(() => _isStartingWalk = true);

    final success = await walkProvider.startWalk(
      destination: destination,
      durationMinutes: _selectedDurationMinutes,
    );

    if (mounted) {
      setState(() => _isStartingWalk = false);
      if (success) {
        Navigator.pushNamed(context, '/active-walk');
      }
    }
  }

  void _handleInstantPanic() {
    final contactsProvider = context.read<ContactsProvider>();
    final settingsProvider = context.read<SettingsProvider>();
    final walkProvider = context.read<WalkProvider>();

    final numbers = contactsProvider.allPhoneNumbers;

    if (numbers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No emergency contacts saved! Add at least one contact first."),
          backgroundColor: AppColors.vividCrimson,
        ),
      );
      return;
    }

    walkProvider.triggerPanic(
      recipientNumbers: numbers,
      settings: settingsProvider.settings,
    );

    Navigator.pushNamed(context, '/panic');
  }

  @override
  Widget build(BuildContext context) {
    final walkProvider = context.watch<WalkProvider>();
    final contactsProvider = context.watch<ContactsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.electricLime,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              "UFIKILE",
              style: TextStyle(letterSpacing: 1.5, fontWeight: FontWeight.w900),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: AppColors.textSecondary),
            onPressed: () => Navigator.pushNamed(context, '/history'),
          ),
          IconButton(
            icon: const Icon(Icons.people_outline, color: AppColors.textSecondary),
            onPressed: () => Navigator.pushNamed(context, '/contacts'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Active Walk Redirect Banner
              if (walkProvider.hasActiveWalk) ...[
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/active-walk'),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.electricLime.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.electricLime, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.directions_walk, color: AppColors.electricLime),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "SAFETY WALK IN PROGRESS",
                                style: TextStyle(
                                  color: AppColors.electricLime,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Destination: ${walkProvider.activeWalk?.destination}",
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, color: AppColors.electricLime, size: 16),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Header Greeting
              const Text(
                "Commute Safely",
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Set your estimated walk time. Emergency contacts will be alerted if you don't check in.",
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 28),

              // Destination Input Card
              Container(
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
                        Icon(Icons.location_on_outlined, color: AppColors.electricLime, size: 20),
                        SizedBox(width: 8),
                        Text(
                          "DESTINATION",
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _destinationController,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
                      decoration: const InputDecoration(
                        hintText: "e.g., Walking to Hatfield Station",
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Duration Selector Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.deepCharcoal,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderOutline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.timer_outlined, color: AppColors.electricLime, size: 20),
                            SizedBox(width: 8),
                            Text(
                              "ESTIMATED TIME",
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          "$_selectedDurationMinutes mins",
                          style: AppTheme.timerTextStyle(
                            fontSize: 16,
                            color: AppColors.electricLime,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _durationPresets.map((minutes) {
                          final isSelected = _selectedDurationMinutes == minutes;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text("$minutes min"),
                              selected: isSelected,
                              onSelected: (_) {
                                setState(() => _selectedDurationMinutes = minutes);
                              },
                              backgroundColor: AppColors.cardSurfaceLight,
                              selectedColor: AppColors.electricLime,
                              checkmarkColor: AppColors.pitchBlack,
                              labelStyle: TextStyle(
                                color: isSelected ? AppColors.pitchBlack : AppColors.textPrimary,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: isSelected ? AppColors.electricLime : AppColors.borderOutline,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Start Walk Primary Button
              ElectricButton(
                label: "START SAFETY WALK",
                icon: Icons.directions_walk,
                isLoading: _isStartingWalk,
                onPressed: _handleStartWalk,
              ),
              const SizedBox(height: 16),

              // Emergency Contact Status Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.deepCharcoal,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderOutline),
                ),
                child: Row(
                  children: [
                    Icon(
                      contactsProvider.contacts.isNotEmpty
                          ? Icons.shield_outlined
                          : Icons.warning_amber_rounded,
                      color: contactsProvider.contacts.isNotEmpty
                          ? AppColors.electricLime
                          : AppColors.warmAmber,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        contactsProvider.contacts.isNotEmpty
                            ? "Active Contacts: ${contactsProvider.contacts.length} saved (${contactsProvider.primaryContact?.name ?? 'Primary'})"
                            : "No emergency contacts! Tap to configure.",
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/contacts'),
                      child: const Text(
                        "MANAGE",
                        style: TextStyle(
                          color: AppColors.electricLime,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Instant SOS Panic Section
              const Divider(),
              const SizedBox(height: 20),
              const Text(
                "IMMEDIATE ASSISTANCE",
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 12),
              ElectricButton(
                label: "INSTANT SOS PANIC",
                variant: ButtonVariant.danger,
                icon: Icons.emergency,
                onPressed: _handleInstantPanic,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
