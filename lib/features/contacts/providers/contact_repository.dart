import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/features/auth/models/user_model.dart';
import 'package:gapino_chat/features/auth/providers/auth_provider.dart';

final usersStreamProvider = StreamProvider<List<UserModel>>((ref) {
  final contactRepo = ref.watch(contactRepositoryProvider);
  return contactRepo.getAllUsers();
});

final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  return ContactRepository(
    firestore: FirebaseFirestore.instance,
    auth: ref.watch(firebaseAuthProvider),
  );
});

class ContactRepository {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  ContactRepository({required this.firestore, required this.auth});
  Stream<List<UserModel>> getAllUsers() {
    return firestore.collection('users').snapshots().map((snapshot) {
      List<UserModel> users = [];
      for (var doc in snapshot.docs) {
        users.add(UserModel.fromMap(doc.data()));
      }
      return users;
    });
  }
}
