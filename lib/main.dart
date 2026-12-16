import 'package:flutter/material.dart';
import 'package:lagoskonnect/app.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/services/api_client.dart';
import 'package:lagoskonnect/services/storage_service.dart';
import 'package:lagoskonnect/services/news_service.dart';
import 'package:lagoskonnect/services/reel_service.dart';
import 'package:lagoskonnect/services/chat_service.dart';
import 'package:lagoskonnect/services/notification_service.dart';
import 'package:lagoskonnect/services/advert_service.dart';
import 'package:lagoskonnect/services/marketplace_service.dart';
import 'package:lagoskonnect/services/job_service.dart';
import 'package:lagoskonnect/services/lga_service.dart';
import 'package:lagoskonnect/services/referral_service.dart';
import 'package:lagoskonnect/services/support_service.dart';
import 'package:lagoskonnect/services/challenge_service.dart';
import 'package:lagoskonnect/services/event_service.dart';
import 'package:lagoskonnect/services/user_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: 'assets/.env');

  final storageService = StorageService();
  await storageService.init();

  final authService = AuthService(storageService: storageService);
  await authService.init();

  // Guards against a burst of parallel 401s (several tabs fetch at once) all
  // trying to tear down the session and bounce to /login.
  var handlingExpiredSession = false;

  final apiClient = ApiClient(
    baseUrl: dotenv.env['API_BASE_URL'] ??
        'https://lagoskonect.com/server/api/v1',
    tokenProvider: () => storageService.cachedToken ?? '',
    onUnauthenticated: () async {
      if (handlingExpiredSession) return;
      handlingExpiredSession = true;
      await authService.handleSessionExpired();
      LagosKonnectApp.navigatorKey.currentState
          ?.pushNamedAndRemoveUntil('/login', (route) => false);
      handlingExpiredSession = false;
    },
  );

  authService.setApiClient(apiClient);

  runApp(LagosKonnectApp(
    authService: authService,
    apiClient: apiClient,
    newsService: NewsService(apiClient),
    reelService: ReelService(apiClient),
    chatService: ChatService(apiClient),
    notificationService: NotificationService(apiClient),
    advertService: AdvertService(apiClient),
    marketplaceService: MarketplaceService(apiClient),
    jobService: JobService(apiClient),
    lgaService: LgaService(apiClient),
    referralService: ReferralService(apiClient),
    supportService: SupportService(apiClient),
    challengeService: ChallengeService(apiClient),
    eventService: EventService(apiClient),
    userService: UserService(apiClient),
    storageService: storageService,
  ));
}
