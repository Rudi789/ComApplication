import 'package:flutter_test/flutter_test.dart';
import 'package:communityapp/models/report.dart';

void main() {
  test('Report.toMap and Report.fromMap roundtrip', () {
    final r = Report(
      id: 'doc123',
      title: 'Broken bench',
      description: 'Bench in park is broken and unsafe',
      category: 'Public Parks',
      location: 'Central Park',
      imageUrl: 'https://example.com/img.jpg',
      userEmail: 'alice@example.com',
      userId: 'uid_abc',
      status: 'Pending',
      createdAt: null,
    );

    final map = r.toMap(includeServerTimestamp: false);

    // map should contain all fields we set (createdAt will be null)
    expect(map['title'], r.title);
    expect(map['description'], r.description);
    expect(map['category'], r.category);
    expect(map['location'], r.location);
    expect(map['imageUrl'], r.imageUrl);
    expect(map['userEmail'], r.userEmail);
    expect(map['userId'], r.userId);
    expect(map['status'], r.status);

    // Create a new Report from the map (simulate Firestore data)
    final from = Report.fromMap(map, id: 'doc123');
    expect(from.id, 'doc123');
    expect(from.title, r.title);
    expect(from.description, r.description);
    expect(from.category, r.category);
    expect(from.location, r.location);
    expect(from.imageUrl, r.imageUrl);
    expect(from.userEmail, r.userEmail);
    expect(from.userId, r.userId);
    expect(from.status, r.status);
  });
}
