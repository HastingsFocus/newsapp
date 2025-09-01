import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/profile_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

final profileServiceProvider = Provider<ProfileService>((ref) => ProfileService());

final profileSetupProvider = FutureProvider.family<bool, String>((ref, uid) async {
  final service = ref.watch(profileServiceProvider);
  return service.isProfileSetup(uid);
});
