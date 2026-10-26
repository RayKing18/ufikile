import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'core/theme/app_theme.dart';
import 'providers/contacts_provider.dart';
import 'providers/walk_provider.dart';
import 'providers/settings_provider.dart';
import 'services/storage_service.dart';
import 'services/shake_service.dart';
import 'screens/home_screen.dart';
import 'screens/active_walk_screen.dart';
import 'screens/warning_screen.dart';
import 'screens/panic_screen.dart';
import 'screens/contacts_screen.dart';
import 'screens/history_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  
  WakelockPlus.enable();

  final prefs = await SharedPreferences.getInstance();
  final storageService = StorageService(prefs);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider(storageService)),
        ChangeNotifierProvider(create: (_) => ContactsProvider(storageService)),
        ChangeNotifierProvider(create: (_) => WalkProvider(storageService)),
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
  final ShakeService _shakeService = ShakeService();

  @override
  void initState() {
    super.initState();
    _shakeService.startListening(() {
      final context = navigatorKey.currentContext;
      if (context != null) {
        final walkProvider = Provider.of<WalkProvider>(context, listen: false);
        final contactsProvider = Provider.of<ContactsProvider>(context, listen: false);
        final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
        
        walkProvider.triggerPanic(
          userName: settingsProvider.userName,
          contacts: contactsProvider.contacts,
        );
        navigatorKey.currentState?.pushReplacementNamed('/panic');
      }
    });
  }

  @override
  void dispose() {
    _shakeService.stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ufikile',
      navigatorKey: navigatorKey,
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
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
