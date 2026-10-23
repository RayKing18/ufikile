import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/contacts_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/walk_provider.dart';
import 'screens/active_walk_screen.dart';
import 'screens/contacts_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/panic_screen.dart';
import 'screens/warning_screen.dart';
import 'services/location_service.dart';
import 'services/shake_service.dart';
import 'services/sms_service.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Enforce portrait mode for safety UI integrity
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final storageService = await StorageService.init();
  final locationService = LocationService();
  final smsService = SmsService();
  final shakeService = ShakeService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ContactsProvider(storageService)),
        ChangeNotifierProvider(create: (_) => WalkProvider(storageService, locationService, smsService)),
        ChangeNotifierProvider(create: (_) => SettingsProvider(storageService)),
        Provider.value(value: shakeService),
      ],
      child: const UfikileApp(),
    ),
  );
}

class UfikileApp extends StatefulWidget {
  const UfikileApp({super.key});

  @override
  State<UfikileApp> createState() => _UfikileAppState();
}

class _UfikileAppState extends State<UfikileApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initShakeListener();
    });
  }

  void _initShakeListener() {
    final shakeService = Provider.of<ShakeService>(context, listen: false);
    final walkProvider = Provider.of<WalkProvider>(context, listen: false);
    final contactsProvider = Provider.of<ContactsProvider>(context, listen: false);

    shakeService.startListening(() async {
      // Trigger emergency panic when hardware shake detected
      await walkProvider.triggerPanic(contactsProvider.allPhoneNumbers);
      _navigatorKey.currentState?.pushNamedAndRemoveUntil('/panic', (route) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ufikile',
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/active-walk': (context) => const ActiveWalkScreen(),
        '/warning': (context) => const WarningScreen(),
        '/panic': (context) => const PanicScreen(),
        '/contacts': (context) => const ContactsScreen(),
        '/history': (context) => const HistoryScreen(),
      },
    );
  }
}
