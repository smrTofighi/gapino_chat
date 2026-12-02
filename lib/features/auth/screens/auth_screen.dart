import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:gapino_chat/core/value/dimens.dart';
import 'package:gapino_chat/core/widgets/app_text_field.dart';
import 'package:gapino_chat/features/auth/providers/auth_repository.dart';
import 'package:gapino_chat/features/auth/screens/widgets/auth_button.dart';
import 'package:gapino_chat/features/auth/screens/widgets/auth_tab_switcher.dart';
import 'package:gapino_chat/features/auth/screens/widgets/gapino_image_cover.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool isLogin = true;
  bool obscurePassword = true;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _submitAuthForm() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لطفاً ایمیل و رمز عبور را وارد کنید.')),
      );
      return;
    }

    if (!isLogin &&
        (_nameController.text.isEmpty || _usernameController.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لطفاً نام و شناسه کاربری را وارد کنید.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      if (isLogin) {
        await ref.read(authRepositoryProvider).signInWithEmail(email, password);
      } else {
        final name = _nameController.text.trim();
        final username = _usernameController.text.trim();
        await ref
            .read(authRepositoryProvider)
            .signUpWithEmail(email, password, username, name);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isLogin ? 'ورود موفقیت‌آمیز بود.' : 'ثبت‌نام موفقیت‌آمیز بود.',
          ),
        ),
      );
    } catch (e) {
      log('Error during authentication: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطا در ورود یا ثبت‌نام: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          width: AppDimens.size(context).width,
          padding: EdgeInsets.all(AppDimens.medium),
          child: SingleChildScrollView(
            child: Column(
              children: [
                GapinoImageCover(),
                Gap(AppDimens.medium),
                const Text(
                  "گپینو",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Gap(AppDimens.small),
                Text(
                  "به گپینو خوش آمدید، گفتگوهای امن، سریع و صمیمی",
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                Gap(AppDimens.large),
    
                AuthTabSwitcher(
                  isLogin: isLogin,
                  onTabChanged: (val) {
                    setState(() {
                      isLogin = val;
                    });
                  },
                ),
    
                Gap(AppDimens.large),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedSize(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        child: !isLogin
                            ? Column(
                                children: [
                                  AppTextField(
                                    icon: LucideIcons.user,
                                    label: 'نام',
                                    controller: _nameController,
                                    hint: 'نام خود را وارد کنید',
                                  ),
    
                                  Gap(AppDimens.medium),
                                  AppTextField(
                                    icon: LucideIcons.atSign,
                                    label: 'شناسه کاربری (ID)',
                                    controller: _usernameController,
                                    hint: 'مانند: mohammad_dev',
                                  ),
    
                                  Gap(AppDimens.medium),
                                ],
                              )
                            : const SizedBox.shrink(),
                      ),
    
                      AppTextField(
                        icon: LucideIcons.mail,
                        label: 'ایمیل',
                        controller: _emailController,
                        hint: 'ایمیل خود را وارد کنید',
                      ),
                      const Gap(AppDimens.medium),
    
                      // Connect the password controller to the field.
                      AppTextField(
                        icon: LucideIcons.lock,
                        label: 'رمز عبور',
                        controller: _passwordController,
                        hint: "********",
                        isPassword: true,
                        obscurePassword: obscurePassword,
                      ),
    
                      Gap(AppDimens.medium),
    
                      if (isLogin) const Gap(AppDimens.large),
    
                      AuthButton(
                        submitAuthForm: _submitAuthForm,
                        isLoading: _isLoading,
                        isLogin: isLogin,
                      ),
                      Gap(AppDimens.large),
    
                      Row(
                        children: [
                          Expanded(
                            child: Divider(color: Colors.grey.shade300),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'یا ادامه با',
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(color: Colors.grey.shade300),
                          ),
                        ],
                      ),
                      Gap(AppDimens.large),
                      // Google sign-in button.
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: OutlinedButton(
                          onPressed: _isLoading
                              ? null
                              : () async {
                                  setState(() => _isLoading = true);
                                  try {
                                    await ref
                                        .read(authRepositoryProvider)
                                        .signInWithGoogle();
                                    ScaffoldMessenger.of(
                                      context,
                                    ).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'ورود با گوگل موفقیت‌آمیز بود',
                                        ),
                                      ),
                                    );
                                  } catch (e) {
                                    ScaffoldMessenger.of(
                                      context,
                                    ).showSnackBar(
                                      SnackBar(content: Text(e.toString())),
                                    );
                                  } finally {
                                    if (mounted) {
                                      setState(() => _isLoading = false);
                                    }
                                  }
                                },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'ورود با حساب گوگل',
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 12),
                              Icon(Icons.public, color: Colors.blue),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
