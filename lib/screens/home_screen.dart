import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../core/theme/app_theme.dart';
import '../providers/walk_provider.dart';
import '../providers/contacts_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/electric_button.dart';
import '../models/walk_record_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _durationMinutes = 15.0;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.sms,
      Permission.location,
      Permission.locationWhenInUse,
    ].request();
  }

  void _showRegistrationDialog(BuildContext context, SettingsProvider settingsProvider) {
    final controller = TextEditingController(text: settingsProvider.userName);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.deepCharcoal,
        title: Text(
          "WELCOME TO UFIKILE",
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppTheme.electricLime),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Please enter your name so emergency contacts know who is traveling.",
              style: GoogleFonts.inter(color: AppTheme.mediumGrey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Your Name",
                labelStyle: const TextStyle(color: AppTheme.mediumGrey),
                focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: AppTheme.electricLime)),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: AppTheme.mediumGrey.withValues(alpha: 0.5))),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                settingsProvider.setUserName(controller.text.trim());
                Navigator.pop(context);
              }
            },
            child: Text("SAVE NAME", style: GoogleFonts.inter(color: AppTheme.electricLime, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showDestinationDialog(BuildContext context, WalkProvider walkProvider, ContactsProvider contactsProvider, SettingsProvider settingsProvider) {
    final destinationController = TextEditingController(text: "Home");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.deepCharcoal,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "WHERE ARE YOU GOING?",
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: destinationController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: "Destination Name",
                  labelStyle: const TextStyle(color: AppTheme.mediumGrey),
                  focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: AppTheme.electricLime)),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: AppTheme.mediumGrey.withValues(alpha: 0.5))),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ["Home", "Work", "Campus", "Store"].map((preset) {
                  return ActionChip(
                    label: Text(preset, style: const TextStyle(color: Colors.white, fontSize: 12)),
                    backgroundColor: AppTheme.pitchBlack,
                    onPressed: () {
                      setModalState(() {
                        destinationController.text = preset;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              ElectricButton(
                text: "CONFIRM & START TRIP",
                icon: Icons.send_rounded,
                backgroundColor: AppTheme.electricLime,
                textColor: AppTheme.pitchBlack,
                onPressed: () {
                  final dest = destinationController.text.trim().isNotEmpty ? destinationController.text.trim() : "their location";
                  Navigator.pop(context);
                  walkProvider.startWalk(
                    durationMinutes: _durationMinutes.toInt(),
                    destination: dest,
                    userName: settingsProvider.userName,
                    contacts: contactsProvider.contacts,
                  );
                  Navigator.pushReplacementNamed(context, '/active-walk');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final walkProvider = Provider.of<WalkProvider>(context);
    final contactsProvider = Provider.of<ContactsProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!settingsProvider.isRegistered) {
        _showRegistrationDialog(context, settingsProvider);
      } else if (walkProvider.hasActiveWalk &&
          walkProvider.activeWalk?.status != WalkStatus.panic &&
          walkProvider.activeWalk?.status != WalkStatus.expired) {
        if (walkProvider.isGracePeriod) {
          Navigator.pushReplacementNamed(context, '/warning');
        } else {
          Navigator.pushReplacementNamed(context, '/active-walk');
        }
      }
    });

    return Scaffold(
      backgroundColor: AppTheme.pitchBlack,
      appBar: AppBar(
        backgroundColor: AppTheme.pitchBlack,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "UFIKILE",
              style: GoogleFonts.inter(fontWeight: FontWeight.w900, letterSpacing: 3.0, color: AppTheme.electricLime),
            ),
            if (settingsProvider.userName.isNotEmpty)
              Text(
                "User: ${settingsProvider.userName}",
                style: GoogleFonts.inter(fontSize: 11, color: AppTheme.mediumGrey),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () => _showRegistrationDialog(context, settingsProvider),
          ),
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            onPressed: () => Navigator.pushNamed(context, '/history'),
          ),
          IconButton(
            icon: const Icon(Icons.people_outline, color: Colors.white),
            onPressed: () => Navigator.pushNamed(context, '/contacts'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Set Safe Walk Timer",
                    style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Automatic SMS notifications & offline satellite location tracking.",
                    style: GoogleFonts.inter(fontSize: 14, color: AppTheme.mediumGrey),
                  ),
                ],
              ),
              Center(
                child: Column(
                  children: [
                    Text(
                      "${_durationMinutes.toInt()}",
                      style: GoogleFonts.spaceMono(fontSize: 80, fontWeight: FontWeight.bold, color: AppTheme.electricLime),
                    ),
                    Text(
                      "MINUTES",
                      style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.mediumGrey, letterSpacing: 2.0),
                    ),
                    const SizedBox(height: 24),
                    Slider(
                      value: _durationMinutes,
                      min: 1.0,
                      max: 60.0,
                      divisions: 59,
                      activeColor: AppTheme.electricLime,
                      inactiveColor: AppTheme.deepCharcoal,
                      onChanged: (val) {
                        setState(() {
                          _durationMinutes = val;
                        });
                      },
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  if (contactsProvider.contacts.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.warmAmber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.warmAmber),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: AppTheme.warmAmber),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "No emergency contacts added yet.",
                              style: GoogleFonts.inter(color: AppTheme.warmAmber, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ElectricButton(
                    text: "START SAFE WALK",
                    icon: Icons.directions_walk,
                    backgroundColor: AppTheme.electricLime,
                    textColor: AppTheme.pitchBlack,
                    onPressed: () {
                      _showDestinationDialog(context, walkProvider, contactsProvider, settingsProvider);
                    },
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
