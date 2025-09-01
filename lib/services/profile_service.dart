import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Check if profile exists for the current user
  Future<bool> isProfileSetup(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.exists;
  }

  // Create or update profile
  Future<void> setProfile({
    required String uid,
    required String username,
    required String dateOfBirth, // changed from age
    required String district,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'username': username,
      'dateOfBirth': dateOfBirth, // updated field
      'district': district,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Get user profile
  Future<Map<String, dynamic>?> getProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.data();
  }
}
