import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/core/utils/network_image_provider.dart';
import 'package:gapino_chat/core/value/colors.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../auth/models/user_model.dart';
import '../auth/providers/auth_repository.dart';
import '../chat/screens/chat_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = false;
  UserModel? _foundUser;
  bool _hasSearched = false;

  void _performSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _hasSearched = true;
      _foundUser = null;
    });

    try {
      final user = await ref.read(authRepositoryProvider).searchUser(query);
      setState(() {
        _foundUser = user;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final foundUserImage = networkImageProvider(_foundUser?.profilePic);
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.onSurface),
        title: 
        Container(
          height: 45,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child:  TextField(
        controller: _searchController,
            decoration: InputDecoration(
              hintText: 'جستجو در چت‌ها، مخاطبین و پیام‌ها...',
              hintStyle: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              prefixIcon: IconButton(
          icon: Icon(
            LucideIcons.search,
            color: Theme.of(context).colorScheme.primary,
          ),
          onPressed: _performSearch,
        ),
             
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 12),
            ),onSubmitted: (_) => _performSearch(),
        autofocus: true,
          ),
        ),
        
      
        
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : (!_hasSearched
              ? Center(
                  child: Text('برای شروع چت، آیدی یا ایمیل دوستت رو سرچ کن', 
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  )))
              : (_foundUser == null
                  ? const Center(
                      child: Text('کاربری با این مشخصات پیدا نشد!', 
                      style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)))
                  : Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          onTap: () {
                            // Open the chat unless the selected user is the current user.
                            final currentUid = ref.read(authRepositoryProvider).auth.currentUser?.uid;
                            if (_foundUser!.uid == currentUid) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('نمی‌تونی با خودت چت کنی!')));
                              return;
                            }
                            
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (context) => ChatScreen(receiver: _foundUser!)),
                            );
                          },
                          leading: CircleAvatar(
                            radius: 25,
                            backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                            backgroundImage: foundUserImage,
                            child: foundUserImage == null
                                ? Text(
                                    _foundUser!.name.isEmpty
                                        ? '?'
                                        : _foundUser!.name.substring(0, 1),
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),
                          title: Text(_foundUser!.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            '@${_foundUser!.username}',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 12,
                            ),
                          ),
                          trailing: const Icon(LucideIcons.messageCircle, color: AppColors.tertiary),
                        ),
                      ),
                    ))),
    );
  }
}