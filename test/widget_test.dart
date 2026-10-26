import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ufikile/services/storage_service.dart';

void main() {
  testWidgets('Storage service initialization test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storageService = StorageService(prefs);
    expect(storageService.getContacts(), isEmpty);
  });
}
