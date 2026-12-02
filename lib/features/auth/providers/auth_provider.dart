import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final authStateProvider = StreamProvider<User?>((ref) {
  Future.delayed(const Duration(seconds: 2)); 
  return ref.watch(firebaseAuthProvider).authStateChanges(); // stream auth state changes
});
