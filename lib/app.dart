import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/theme/app_theme.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/services/api_client.dart';
import 'package:lagoskonnect/services/news_service.dart';
import 'package:lagoskonnect/services/reel_service.dart';
import 'package:lagoskonnect/services/chat_service.dart';
import 'package:lagoskonnect/services/notification_service.dart';
import 'package:lagoskonnect/services/advert_service.dart';
import 'package:lagoskonnect/services/marketplace_service.dart';
import 'package:lagoskonnect/services/job_service.dart';
import 'package:lagoskonnect/services/storage_service.dart';
import 'package:lagoskonnect/pages/main_page.dart';
import 'package:lagoskonnect/pages/auth/login_page.dart';
import 'package:lagoskonnect/pages/auth/register_page.dart';
import 'package:lagoskonnect/pages/auth/two_factor_page.dart';
import 'package:lagoskonnect/pages/auth/verify_otp_page.dart';
import 'package:lagoskonnect/pages/splash_page.dart';
import 'package:lagoskonnect/pages/onboarding_page.dart';
import 'package:lagoskonnect/pages/auth/welcome_page.dart';
import 'package:lagoskonnect/pages/app/notification_page.dart';

class LagosKonnectApp extends StatelessWidget {
  /// Lets non-widget code (e.g. the API client's 401 hook) drive navigation.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  final AuthService authService;
  final ApiClient apiClient;
  final NewsService newsService;
  final ReelService reelService;
  final ChatService chatService;
  final NotificationService notificationService;
  final AdvertService advertService;
  final MarketplaceService marketplaceService;
  final JobService jobService;
  final StorageService storageService;

  const LagosKonnectApp({
    super.key,
    required this.authService,
    required this.apiClient,
    required this.newsService,
    required this.reelService,
    required this.chatService,
    required this.notificationService,
    required this.advertService,
    required this.marketplaceService,
    required this.jobService,
    required this.storageService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authService),
        Provider.value(value: apiClient),
        Provider.value(value: newsService),
        Provider.value(value: reelService),
        Provider.value(value: chatService),
        Provider.value(value: notificationService),
        Provider.value(value: advertService),
        Provider.value(value: marketplaceService),
        Provider.value(value: jobService),
        Provider.value(value: storageService),
      ],
      child: Consumer<AuthService>(
        builder: (context, auth, _) {
          return MaterialApp(
            title: 'Lagos Konnect',
            debugShowCheckedModeBanner: false,
            navigatorKey: LagosKonnectApp.navigatorKey,
            theme: AppTheme.lightTheme,
            home: const SplashPage(),
            routes: {
              '/splash': (_) => const SplashPage(),
              '/onboarding': (_) => const OnboardingPage(),
              '/welcome': (_) => const WelcomePage(),
              '/home': (_) => const MainPage(),
              '/login': (_) => const LoginPage(),
              '/register': (_) => const RegisterPage(),
              '/notifications': (_) => const NotificationPage(),
            },
            onGenerateRoute: (settings) {
              if (settings.name == '/login/2fa') {
                final partialToken = settings.arguments as String? ?? '';
                return MaterialPageRoute(
                  builder: (_) => TwoFactorPage(partialToken: partialToken),
                );
              }
              if (settings.name == '/register/verify') {
                final args = settings.arguments as Map<String, dynamic>?;
                return MaterialPageRoute(
                  builder: (_) => VerifyOtpPage(
                    userId: args?['userId'] as int? ?? 0,
                    email: args?['email'] as String? ?? '',
                  ),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}
