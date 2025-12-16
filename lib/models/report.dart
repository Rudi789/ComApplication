import 'package:cloud_firestore/cloud_firestore.dart';

class Report {
  final String? id;
  final String title;
  final String description;
  final String category;
  final String location;
  final String imageUrl;
  final String userEmail;
  final String userId;
  final DateTime? createdAt;
  final String status;

  Report({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.imageUrl,
    required this.userEmail,
    required this.userId,
    this.createdAt,
    this.status = 'Pending',
  });

  factory Report.fromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Report.fromMap(data, id: doc.id);
  }

  /// Convert to a map suitable for Firestore.
  /// If [includeServerTimestamp] is true and [createdAt] is null, the map will
  /// include FieldValue.serverTimestamp() so Firestore fills it in.
  Map<String, dynamic> toMap({bool includeServerTimestamp = true}) {
    final map = <String, dynamic>{
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'imageUrl': imageUrl,
      'userEmail': userEmail,
      'userId': userId,
      'status': status,
    };

    if (createdAt != null) {
      map['createdAt'] = Timestamp.fromDate(createdAt!);
    } else if (includeServerTimestamp) {
      map['createdAt'] = FieldValue.serverTimestamp();
    } else {
      map['createdAt'] = null;
    }

    return map;
  }

  static Report fromMap(Map<String, dynamic> map, {required String id}) {
    DateTime? created;
    final raw = map['createdAt'];
    if (raw is Timestamp) {
      created = raw.toDate();
    } else if (raw is DateTime) {
      created = raw;
    } else {
      created = null;
    }

    return Report(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      location: map['location'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      userEmail: map['userEmail'] ?? '',
      userId: map['userId'] ?? '',
      createdAt: created,
      status: map['status'] ?? 'Pending',
    );
  }
}
