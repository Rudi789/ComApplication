import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String?> uploadProfileImage(String userId, File imageFile) async {
    try {
      Reference ref = _storage.ref().child('profile_images/$userId.jpg');
      await ref.putFile(imageFile);
      String downloadUrl = await ref.getDownloadURL();
      // Save the download URL to the user's Firestore document
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'profileImage': downloadUrl,
      });

      return downloadUrl;
    } catch (e) {
      debugPrint('Upload error: $e');
      return null;
    }
  }
}
