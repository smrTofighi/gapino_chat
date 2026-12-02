import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/features/chat/screens/widgets/chats_header.dart';
import 'package:gapino_chat/features/chat/screens/widgets/chats_list.dart';

class ChatsScreen extends ConsumerWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Column(
        children: [
          ChatsHeader(),
          Expanded(child: SingleChildScrollView(child: ChatsList())),
        ],
      ),
    );
  }
}
