import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:gapino_chat/core/theme/theme_provider.dart';
import 'package:gapino_chat/core/value/dimens.dart';
import 'package:gapino_chat/features/settings/screens/widgets/profile_card.dart';
import 'package:gapino_chat/features/settings/screens/widgets/setting_item.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../auth/providers/auth_provider.dart';
import '../../chat/providers/chat_repository.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(firebaseAuthProvider).currentUser?.uid;
    final userAsync = currentUserId != null
        ? ref.watch(userDataStreamProvider(currentUserId))
        : const AsyncValue.loading();
    return Scaffold(
      body: SafeArea(
        child: userAsync.when(
          data: (user) => SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                ProfileCard(user: user),
                Gap(AppDimens.large),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'ظاهر برنامه',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Gap(AppDimens.small),
                Material(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      // Dark mode toggle.
                      SwitchListTile(
                        title: Text(
                          'حالت تاریک',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        secondary: Icon(
                          LucideIcons.moon,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        value:
                            ref.watch(themeProvider).themeMode ==
                            ThemeMode.dark,
                        onChanged: (isDark) => ref
                            .read(themeProvider.notifier)
                            .toggleTheme(isDark),
                      ),
                      const Divider(height: 1),
                      // Color selection.
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children:
                              [
                                    const Color(0xFF8B5CF6), // Purple
                                    const Color(0xFF3B82F6), // Blue
                                    const Color(0xFF10B981), // Green
                                    const Color(0xFFF43F5E), // Pink
                                  ]
                                  .map(
                                    (color) => GestureDetector(
                                      onTap: () => ref
                                          .read(themeProvider.notifier)
                                          .changeColor(color),
                                      child: CircleAvatar(
                                        backgroundColor: color,
                                        radius: 20,
                                        child:
                                            ref
                                                    .watch(themeProvider)
                                                    .primaryColor ==
                                                color
                                            ? const Icon(
                                                Icons.check,
                                                color: Colors.white,
                                              )
                                            : null,
                                      ),
                                    ),
                                  )
                                  .toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                Gap(AppDimens.large),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'حساب کاربری و امنیت',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Gap(AppDimens.small),
                Material(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      SettingItem(
                        icon: LucideIcons.logOut,
                        title: 'خروج از حساب کاربری',
                        subtitle: 'خروج از همه دستگاه‌ها',
                        iconColor: Colors.red,
                        onTap: () async {
                          final auth = ref.read(firebaseAuthProvider);
                          await auth.signOut();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(child: Text('خطا: $e')),
        ),
      ),
    );
  }
}
