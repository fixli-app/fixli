// lib/main.dart

import 'dart:async';
import 'dart:io'; // ✅ TILLAGD: För att hantera SocketException
import 'dart:ui'; // ✅ TILLAGD: För att hantera PlatformDispatcher
import 'package:firebase_core/firebase_core.dart';
import 'package:fixli_app/config/supabase_keys.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/onboarding_provider.dart';
import 'package:fixli_app/presentation/screens/home_screen.dart';
import 'package:fixli_app/presentation/screens/onboarding_screen.dart';
import 'package:fixli_app/presentation/screens/reset_password_screen.dart';
import 'package:fixli_app/presentation/screens/welcome_screen.dart';
import 'package:fixli_app/service_locator.dart';
// ✅ TILLAGD IMPORT: För att kunna starta notis-tjänsten
import 'package:fixli_app/services/push_notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'package:timeago/timeago.dart' as timeago;
import 'package:fixli_app/presentation/widgets/offline_monitor.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await supabase.Supabase.initialize(
    url: SupaKeys.url,
    anonKey: SupaKeys.anonKey,
  );

  await Firebase.initializeApp();

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  timeago.setLocaleMessages('sv', timeago.SvMessages());

  setupLocator();

  // ✅ VIKTIGT TILLÄGG: Startar push-tjänsten (frågar om lov + lyssnar)
  await locator<PushNotificationService>().initialize();

  // ---------------------------------------------------------------------------
  // ✅ KIRURGISK LÖSNING: Global Felhantering för Nätverk/Supabase
  // ---------------------------------------------------------------------------
  // Detta hindrar appen från att krascha när Supabase tappar kontakten
  PlatformDispatcher.instance.onError = (error, stack) {
    final errorString = error.toString();

    // Om felet handlar om nätverk eller Supabase Realtime -> Ignorera kraschen
    if (error is SocketException ||
        errorString.contains('SocketException') ||
        errorString.contains('RealtimeSubscribeException') ||
        errorString.contains('Failed host lookup')) {
      // Vi returnerar true för att säga "Vi har hanterat felet, krascha inte"
      return true;
    }

    // Släpp igenom andra oväntade fel (så vi kan se buggar i koden)
    return false;
  };
  // ---------------------------------------------------------------------------

  runApp(const ProviderScope(child: FixliApp()));
}

class FixliApp extends ConsumerStatefulWidget {
  const FixliApp({super.key});

  @override
  ConsumerState<FixliApp> createState() => _FixliAppState();
}

class _FixliAppState extends ConsumerState<FixliApp> {
  StreamSubscription<supabase.AuthState>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _setupAuthRedirect();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  // ✅ ÄNDRAD: Hanterar nu ENDAST lösenordsåterställning
  void _setupAuthRedirect() {
    _authSubscription = supabase.Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final event = data.event;

      // Händelse 1: Användaren klickar på återställningslänken
      if (event == supabase.AuthChangeEvent.passwordRecovery) {
        // Navigera till ResetPasswordScreen. Inloggning hanteras av AuthProvider.
        navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const ResetPasswordScreen(isFromProfile: false)),
              (route) => route.isFirst,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // ✅ ÄNDRAD: Vi lyssnar nu på AuthProvider för att styra all navigering.
    ref.listen<AuthState>(authProvider, (previous, next) {

      // ✅ NYTT: Kolla om man var "inne" (autentiserad eller gäst)
      final wasInApp = previous?.isAuthenticated == true || (previous?.isGuest == true);
      // ✅ NYTT: Kolla om man är "inne" nu
      final isInApp = next.isAuthenticated == true || next.isGuest == true;

      // Användaren har precis loggats in eller blivit gäst
      if (!wasInApp && isInApp) {
        navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
              (route) => false,
        );
      }
      // Användaren har precis loggats ut (från konto eller gästläge)
      if (wasInApp && !isInApp) {
        navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
              (route) => false,
        );
      }
    });

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Fixli',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          primary: Colors.teal,
          secondary: Colors.amber,
          background: const Color(0xFFF5F5F5),
        ),
        textTheme: GoogleFonts.nunitoSansTextTheme(Theme.of(context).textTheme),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          elevation: 1,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
          fillColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
        ),
        cardTheme: CardTheme(
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),

      // ✅ TILLAGD: Wrappar hela appen med OfflineMonitor
      builder: (context, child) {
        return OfflineMonitorWrapper(child: child);
      },

      home: const AppEntryPoint(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [ Locale('sv', 'SE'), Locale('en', 'US') ],
      locale: const Locale('sv', 'SE'),
    );
  }
}

class AppEntryPoint extends ConsumerWidget {
  const AppEntryPoint({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboardingState = ref.watch(onboardingNotifierProvider);

    return onboardingState.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) => const Scaffold(body: Center(child: Text('Kunde inte ladda app-inställningar'))),
      data: (hasSeenOnboarding) {
        if (hasSeenOnboarding) {
          return const AuthNavigator();
        } else {
          return const OnboardingScreen();
        }
      },
    );
  }
}

class AuthNavigator extends ConsumerWidget {
  const AuthNavigator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    if (authState.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    // ✅ ÄNDRAD: Släpp in om isAuthenticated ELLER gäst
    if (authState.isAuthenticated || authState.isGuest) {
      return const HomeScreen();
    } else {
      return const WelcomeScreen();
    }
  }
}