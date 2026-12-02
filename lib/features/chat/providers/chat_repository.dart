import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/features/auth/models/user_model.dart';
import 'package:gapino_chat/features/auth/providers/auth_provider.dart';
import 'package:gapino_chat/features/chat/models/chat_contact_model.dart';
import 'package:gapino_chat/features/chat/models/message_model.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(
    firestore: FirebaseFirestore.instance,
    auth: ref.watch(firebaseAuthProvider),
  );
});

final chatStreamProvider = StreamProvider.family<List<MessageModel>, String>((
  ref,
  receiverId,
) {
  final chatRepo = ref.watch(chatRepositoryProvider);
  return chatRepo.getChatStream(receiverId);
});

final chatContactsStreamProvider = StreamProvider<List<ChatContactModel>>((
  ref,
) {
  final chatRepo = ref.watch(chatRepositoryProvider);
  return chatRepo.getChatContacts();
});

final userDataStreamProvider = StreamProvider.family<UserModel, String>((
  ref,
  userId,
) {
  final firestore = ref.watch(chatRepositoryProvider).firestore;
  return firestore.collection('users').doc(userId).snapshots().map((doc) {
    return UserModel.fromMap(doc.data()!);
  });
});
final typingStatusProvider = StreamProvider.family<bool, String>((
  ref,
  receiverId,
) {
  return ref.watch(chatRepositoryProvider).getUserTypingStatus(receiverId);
});
final unreadMessagesProvider = StreamProvider.family<int, String>((
  ref,
  receiverUserId,
) {
  return ref
      .watch(chatRepositoryProvider)
      .getUnreadMessagesCount(receiverUserId);
});

class ChatRepository {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;
  ChatRepository({required this.firestore, required this.auth});

  Stream<int> getUnreadMessagesCount(String receiverUserId) {
    return firestore
        .collection('users')
        .doc(auth.currentUser!.uid) // Open the current user's profile.
        .collection('chats')
        .doc(receiverUserId) // Open the conversation with this user.
        .collection('messages')
        .where(
          'senderId',
          isEqualTo: receiverUserId,
        ) // Count only messages sent by the other user.
        .where('isSeen', isEqualTo: false) // Include only unread messages.
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.length,
        ); // Return the unread message count.
  }

  Future<void> setTypingStatus(String receiverUserId, bool isTyping) async {
    try {
      await firestore
          .collection('users')
          .doc(receiverUserId) // Open the recipient's profile.
          .collection('chats')
          .doc(auth.currentUser!.uid) // Open the current user's conversation.
          .update({
            'isTyping': isTyping,
          }); // Update the current user's typing status.
    } catch (e) {
      // The conversation may not exist yet, so there may be nothing to update.
    }
  }

  // 3. Stream the other user's typing status.
  Stream<bool> getUserTypingStatus(String receiverUserId) {
    return firestore
        .collection('users')
        .doc(auth.currentUser!.uid) // Open the current user's profile.
        .collection('chats')
        .doc(receiverUserId) // Check the conversation with the other user.
        .snapshots()
        .map((snapshot) {
          if (snapshot.exists && snapshot.data()!.containsKey('isTyping')) {
            return snapshot.data()!['isTyping'] ?? false;
          }
          return false;
        });
  }

  Future<void> setChatMessageSeen(
    String receiverUserId,
    String messageId,
  ) async {
    try {
      var currentUserId = auth.currentUser!.uid;

      await firestore
          .collection('users')
          .doc(currentUserId)
          .collection('chats')
          .doc(receiverUserId)
          .collection('messages')
          .doc(messageId)
          .update({'isSeen': true});

      await firestore
          .collection('users')
          .doc(receiverUserId)
          .collection('chats')
          .doc(currentUserId)
          .collection('messages')
          .doc(messageId)
          .update({'isSeen': true});
    } catch (e) {}
  }

  Stream<List<ChatContactModel>> getChatContacts() {
    return firestore
        .collection('users')
        .doc(auth.currentUser!.uid) // Open the current user's profile.
        .collection('chats') // Open recent conversations.
        .orderBy(
          'timeSent',
          descending: true,
        ) // Sort from newest to oldest.
        .snapshots()
        .map((snapshot) {
          List<ChatContactModel> contacts = [];
          for (var doc in snapshot.docs) {
            contacts.add(ChatContactModel.fromMap(doc.data()));
          }
          return contacts;
        });
  }

  Stream<List<MessageModel>> getChatStream(String receiverId) {
    return firestore
        .collection('users')
        .doc(auth.currentUser!.uid) // Open the current user's profile.
        .collection('chats')
        .doc(receiverId) // Open the conversation with this user.
        .collection('messages') // Open the messages collection.
        .orderBy('timeSent') // Sort by send time, oldest first.
        .snapshots() // Listen for live updates.
        .map((snapshot) {
          List<MessageModel> messages = [];
          for (var doc in snapshot.docs) {
            messages.add(MessageModel.fromMap(doc.data()));
          }
          return messages;
        });
  }

  Future<void> _saveContactData(
    UserModel senderUserData,
    UserModel receiverUserData,
    String text,
    DateTime timeSent,
  ) async {
    log(receiverUserData.username);
    log(receiverUserData.profilePic);
    log(senderUserData.username);
    log(senderUserData.profilePic);
    // Update the recipient's conversation entry.
    var senderChatContact = ChatContactModel(
      name: receiverUserData.name,
      profilePic: receiverUserData.profilePic, // Use the recipient's profile picture.
      contactId: receiverUserData.uid,
      timeSent: timeSent,
      lastMessage: text,
    );
    var receiverChatContact = ChatContactModel(
      name: senderUserData.name,
      profilePic: senderUserData.profilePic, // Use the sender's profile picture.
      contactId: senderUserData.uid,
      timeSent: timeSent,
      lastMessage: text,
    );
    await firestore
        .collection('users')
        .doc(receiverUserData.uid)
        .collection('chats') // Recent conversations.
        .doc(senderUserData.uid)
        .set(receiverChatContact.toMap());

    // Update the sender's conversation entry.

    await firestore
        .collection('users')
        .doc(senderUserData.uid)
        .collection('chats')
        .doc(receiverUserData.uid)
        .set(senderChatContact.toMap());
  }

  // 2. Send a message.
  Future<void> sendMessage({
    required UserModel receiverUserData,
    required String text,
  }) async {
    try {
      var timeSent = DateTime.now();
      // Generate a message ID using Firestore.
      var messageId = firestore.collection('users').doc().id;
      var senderId = auth.currentUser!.uid;

      // Fetch current user data to save in the recipient's conversation list.
      // 1. Get the sender's latest data.
      var senderDoc = await firestore.collection('users').doc(senderId).get();
      var senderUserData = UserModel.fromMap(senderDoc.data()!);

      // 2. Get the recipient's latest data.
      var receiverDoc = await firestore
          .collection('users')
          .doc(receiverUserData.uid)
          .get();
      var freshReceiverUserData = UserModel.fromMap(receiverDoc.data()!);

      // 3. Pass the latest data for both users.
      await _saveContactData(
        senderUserData,
        freshReceiverUserData,
        text,
        timeSent,
      );

      // Step 2: Create the message model.
      var message = MessageModel(
        senderId: senderId,
        receiverId: receiverUserData.uid,
        text: text,
        timeSent: timeSent,
        messageId: messageId,
        isSeen: false,
      );

      // Step 3: Save the message in the sender's conversation history.
      await firestore
          .collection('users')
          .doc(senderId)
          .collection('chats')
          .doc(receiverUserData.uid)
          .collection('messages')
          .doc(messageId)
          .set(message.toMap());

      // Step 4: Save the message in the recipient's conversation history.
      await firestore
          .collection('users')
          .doc(receiverUserData.uid)
          .collection('chats')
          .doc(senderId)
          .collection('messages')
          .doc(messageId)
          .set(message.toMap());
    } catch (e) {
      throw Exception('خطا در ارسال پیام: $e');
    }
  }
}
