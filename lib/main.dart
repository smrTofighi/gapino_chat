import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/core/theme/app_theme.dart';
import 'package:gapino_chat/core/theme/theme_provider.dart';
import 'package:gapino_chat/features/auth/providers/auth_provider.dart';
import 'package:gapino_chat/features/auth/providers/auth_repository.dart';
import 'package:gapino_chat/features/auth/screens/auth_screen.dart';
import 'package:gapino_chat/features/main/main_screen.dart';
import 'package:gapino_chat/features/splash/screens/spash_screen.dart';
import 'package:gapino_chat/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ProviderScope(child: GapinoApp()));
}

class GapinoApp extends ConsumerStatefulWidget {
  const GapinoApp({super.key});

  @override
  ConsumerState<GapinoApp> createState() => _GapinoAppState();
}

class _GapinoAppState extends ConsumerState<GapinoApp> with WidgetsBindingObserver {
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
    final authState = ref.watch(authStateProvider);
    final themeState = ref.watch(themeProvider);
    return MaterialApp(
      title: 'گپینو',
      debugShowCheckedModeBanner: false,
      themeMode: themeState.themeMode,
      theme: AppTheme.lightTheme(primaryColor: themeState.primaryColor),
      darkTheme: AppTheme.darkTheme(primaryColor: themeState.primaryColor),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fa', 'IR'),
      ],
      locale: const Locale('fa', 'IR'),
      home: authState.when(
        data: (user) => user == null ? const AuthScreen() : MainScreen(),
        error: (error, stackTrace) =>
            Scaffold(body: Center(child: Text('خطا در ارتباط: $error'))),
        loading: () => SplashScreen(),
      ),
    );
  }
}