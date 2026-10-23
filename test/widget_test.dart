import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ufikile/main.dart';
import 'package:ufikile/providers/contacts_provider.dart';
import 'package:ufikile/providers/settings_provider.dart';
import 'package:ufikile/providers/walk_provider.dart';
import 'package:ufikile/services/location_service.dart';
import 'package:ufikile/services/sms_service.dart';
import 'package:ufikile/services/storage_service.dart';

void main() {
  testWidgets('App initial render test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storageService = await StorageService.init();
    final locationService = LocationService();
    final smsService = SmsService();

    final contactsProvider = ContactsProvider(storageService);
    final walkProvider = WalkProvider(storageService, locationService, smsService);
    final settingsProvider = SettingsProvider(storageService);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: contactsProvider),
          ChangeNotifierProvider.value(value: walkProvider),
          ChangeNotifierProvider.value(value: settingsProvider),
        ],
        child: const UfikileApp(),
      ),
    );

    expect(find.byType(UfikileApp), findsOneWidget);
  });
}
