import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/features/search/search_screen.dart';
import 'package:gapino_chat/features/contacts/providers/contact_repository.dart';
import 'package:gapino_chat/features/contacts/screens/widgets/contact_item.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../auth/providers/auth_provider.dart';

class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersStream = ref.watch(usersStreamProvider);
    final currentUser = ref.watch(firebaseAuthProvider).currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('مخاطبین گپینو', style: TextStyle(fontSize: 18)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SearchScreen()),
              );
            },
          ),
        ],
      ),
      body: usersStream.when(
        data: (users) {
          final filteredUsers = users
              .where((user) => user.uid != currentUser?.uid)
              .toList();
          if (filteredUsers.isEmpty) {
            return Center(
              child: Text(
                'هنوز کاربری در گپینو ثبت‌نام نکرده است.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            );
          }
          return ListView.builder(
            itemCount: filteredUsers.length,
            itemBuilder: (context, index) {
              final user = filteredUsers[index];
              return ContactItem(user: user);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text('خطا در دریافت اطلاعات: $error')),
      ),
    );
  }
}
