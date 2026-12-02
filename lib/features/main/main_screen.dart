import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/features/auth/providers/auth_repository.dart';
import 'package:gapino_chat/features/chat/screens/chats_screen.dart';
import 'package:gapino_chat/features/contacts/screens/contact_screen.dart';
import 'package:gapino_chat/features/main/bottom_navigation_bar.dart';
import 'package:gapino_chat/features/settings/screens/settings_screen.dart';
import 'package:gapino_chat/features/story/screens/stories_screen.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen>
    with WidgetsBindingObserver {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    ChatsScreen(),
    StoriesScreen(),
    ContactsScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    switch (state) {
      case AppLifecycleState.resumed:
        ref.read(authRepositoryProvider).setUserState(true);
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        ref.read(authRepositoryProvider).setUserState(false);
        break;
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: AppBottomNavigationBar(
        index: _currentIndex,
        onTabChanged: (newIndex) {
          setState(() {
            _currentIndex = newIndex; // Switch tabs and rebuild the screen.
          });
        },
      ),
    );
  }
}
