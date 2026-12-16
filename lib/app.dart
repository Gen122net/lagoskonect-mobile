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
import 'package:lagoskonnect/services/dm_service.dart';
import 'package:lagoskonnect/services/lga_service.dart';
import 'package:lagoskonnect/services/referral_service.dart';
import 'package:lagoskonnect/services/support_service.dart';
import 'package:lagoskonnect/services/challenge_service.dart';
import 'package:lagoskonnect/services/event_service.dart';
import 'package:lagoskonnect/services/user_service.dart';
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
import 'package:lagoskonnect/widgets/common/app_page_scaffold.dart';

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
  final LgaService lgaService;
  final ReferralService referralService;
  final SupportService supportService;
  final ChallengeService challengeService;
  final EventService eventService;
  final UserService userService;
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
    required this.lgaService,
    required this.referralService,
    required this.supportService,
    required this.challengeService,
    required this.eventService,
    required this.userService,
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
        Provider.value(value: lgaService),
        Provider.value(value: referralService),
        Provider.value(value: supportService),
        Provider.value(value: challengeService),
        Provider.value(value: eventService),
        Provider.value(value: userService),
        Provider.value(value: DmService(apiClient)),
        Provider.value(value: storageService),
      ],
      child: Consumer<AuthService>(
        builder: (context, auth, _) {
          return MaterialApp(
            title: 'LagosKonect',
            debugShowCheckedModeBanner: false,
            navigatorKey: LagosKonnectApp.navigatorKey,
            theme: AppTheme.lightTheme,
            home: const SplashPage(),
            routes: {
              '/splash': (_) => const SplashPage(),
              '/onboarding': (_) => const OnboardingPage(),
              '/welcome': (_) => const WelcomePage(),
              '/login': (_) => const LoginPage(),
              '/register': (_) => const RegisterPage(),
              '/notifications': (_) =>
                  const AppPageScaffold(page: NotificationPage()),
            },
            onGenerateRoute: (settings) {
              if (settings.name == '/home') {
                // arguments: which bottom-nav tab to land on (int), so the
                // drawer can jump straight to a tab instead of only ever
                // opening on Home. Defaults to Home (0).
                final initialIndex = settings.arguments as int? ?? 0;
                return MaterialPageRoute(
                  builder: (_) => MainPage(initialIndex: initialIndex),
                );
              }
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
