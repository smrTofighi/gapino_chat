import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/features/auth/models/user_model.dart';
import 'package:gapino_chat/features/auth/providers/auth_provider.dart';
import 'package:google_sign_in/google_sign_in.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    auth: ref.read(firebaseAuthProvider),
    firestore: FirebaseFirestore.instance,
  );
});

class AuthRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  AuthRepository({required this.auth, required this.firestore});

  // Check whether the username is unique.
  Future<bool> isUsernameUnique(String username) async {
    final currentUid = auth.currentUser!.uid;
    final result = await firestore.collection('users').where('username', isEqualTo: username).get();
    
    // The username is unique if unused or already owned by the current user.
    return result.docs.isEmpty || result.docs.first.id == currentUid;
  }

  // Find a user by username or email.
  Future<UserModel?> searchUser(String query) async {
    log(query.toString());
    try {
      // Normalize the email query to make the search case-insensitive.
      final cleanQuery = query.trim().toLowerCase();

      // 1. Search by username.
      var snapshot = await firestore
          .collection('users')
          .where('username', isEqualTo: query.trim())
          .get();
          log(query.toString());
          log(snapshot.docs.toString());

      if (snapshot.docs.isNotEmpty) {
        return UserModel.fromMap(snapshot.docs.first.data());
      }

      // 2. If no username matches, search by email.
      snapshot = await firestore
          .collection('users')
          .where('email', isEqualTo: cleanQuery)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return UserModel.fromMap(snapshot.docs.first.data());
      }

      // No matching user was found.
      return null;
    } catch (e) {
      throw Exception('خطا در جستجو: $e');
    }
  }

  // Update any supplied profile fields.
  Future<void> updateProfile({String? name, String? username, String? profilePicUrl}) async {
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (username != null) updates['username'] = username;
    if (profilePicUrl != null) updates['profilePic'] = profilePicUrl;
    
    if (updates.isNotEmpty) {
      await firestore.collection('users').doc(auth.currentUser!.uid).update(updates);
    }
  }

  void setUserState(bool isOnline) async {
    if(auth.currentUser != null) {
      await firestore.collection('users').doc(auth.currentUser!.uid).update({
        'isOnline': isOnline,
        'lastSeen': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  Future<void> signOut() async {
    try {
      if (auth.currentUser != null) {
        await firestore.collection('users').doc(auth.currentUser!.uid).update({
          'isOnline': false,
          'lastSeen': DateTime.now().millisecondsSinceEpoch,
        });
        await auth.signOut();
      }
    } catch (e) {
      throw Exception('خطا در خروج: $e');
    }
  }

  
  Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      return await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      throw Exception('خطا در ورود: $e');
    }
  }

  Future<void> _saveUserToFirestore(
    User user,
    String name,
    String username,
  ) async {
    final userModel = UserModel(
      uid: user.uid,
      email: user.email ?? '',
      name: name,
      username: username,
      lastSeen: DateTime.now(),
      profilePic: "",
      
    );
    // Store the user in the users collection using their UID as the document ID.
    await firestore.collection('users').doc(user.uid).set(userModel.toMap());
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final googleSignIn = GoogleSignIn.instance;

      await googleSignIn.initialize();

      final GoogleSignInAccount googleUser = await googleSignIn.authenticate();

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final clientAuth = await googleUser.authorizationClient
          .authorizationForScopes(['email', 'profile']);
      if (clientAuth == null) {
        throw Exception('خطا در ورود با گوگل: عدم دسترسی به توکن');
      }

      final credential = GoogleAuthProvider.credential(
        accessToken: clientAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCred = await auth.signInWithCredential(credential);

      if (userCred.user != null &&
          userCred.additionalUserInfo?.isNewUser == true) {
        await _saveUserToFirestore(
          userCred.user!,
          googleUser.displayName ?? 'کاربر گوگل',
          googleUser.displayName ?? 'کاربر گوگل',
        );
      }

      return userCred;
    } catch (e) {
      throw Exception('خطا در ورود با گوگل: $e');
    }
  }

  Future<UserCredential?> signUpWithEmail(
    String email,
    String password,
    String username,
    String name,
  ) async {
    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        await _saveUserToFirestore(credential.user!, name, username);
      }
      return credential;
    } catch (e) {
      throw Exception('خطا در ثبت نام: $e');
    }
  }
}
