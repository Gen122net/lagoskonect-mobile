import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/app.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/services/api_client.dart';
import 'package:lagoskonnect/services/storage_service.dart';
import 'package:lagoskonnect/services/news_service.dart';
import 'package:lagoskonnect/services/reel_service.dart';
import 'package:lagoskonnect/services/chat_service.dart';
import 'package:lagoskonnect/services/notification_service.dart';
import 'package:lagoskonnect/services/advert_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  final storageService = StorageService();
  await storageService.init();

  final authService = AuthService(storageService: storageService);
  await authService.init();

  final apiClient = ApiClient(
    baseUrl: dotenv.env['API_BASE_URL'] ??
        'http://10.0.2.2:8000/server/api/v1',
    tokenProvider: () => storageService.cachedToken ?? '',
    onUnauthenticated: () {
      authService.setToken('');
      storageService.clearAll();
      authService.notifyListeners();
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
  ));
}
