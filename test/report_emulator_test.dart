import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:communityapp/models/report.dart';
import 'package:communityapp/services/report_service.dart';

/// This test requires the Firestore emulator to be running locally:
///
/// Start the emulator from your project root:
///   firebase emulators:start --only firestore
///
/// Then run:
///   flutter test test/report_emulator_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Firebase.initializeApp();
    // Connect to local emulator
    ReportService.connectToEmulator(host: 'localhost', port: 8080);
  });

  test('create -> read report via emulator', () async {
    final service = ReportService();

    final report = Report(
      title: 'Test create report',
      description: 'This is a test created against the emulator',
      category: 'Other',
      location: '0,0',
      imageUrl: 'http://example.com/test.jpg',
      userEmail: 'test@example.com',
      userId: 'test-uid-123',
      // Provide an explicit createdAt so the test does not rely on server timestamps
      createdAt: DateTime.now(),
    );

    final id = await service.createReportGetId(report);

    // small delay to let emulator process
    await Future.delayed(const Duration(milliseconds: 200));

    final fetched = await service.getReportById(id);
    expect(fetched, isNotNull);
    expect(fetched!.title, 'Test create report');
    expect(fetched.description, contains('test created'));
    expect(fetched.category, 'Other');
    // createdAt should be present and a DateTime
    expect(fetched.createdAt, isA<DateTime>());

    // cleanup
    await service.deleteReport(id);
  });
}
