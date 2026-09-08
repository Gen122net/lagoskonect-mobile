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
import 'package:lagoskonnect/pages/main_page.dart';
import 'package:lagoskonnect/pages/auth/login_page.dart';
import 'package:lagoskonnect/pages/auth/register_page.dart';

class LagosKonnectApp extends StatelessWidget {
  final AuthService authService;
  final ApiClient apiClient;
  final NewsService newsService;
  final ReelService reelService;
  final ChatService chatService;
  final NotificationService notificationService;
  final AdvertService advertService;

  const LagosKonnectApp({
    super.key,
    required this.authService,
    required this.apiClient,
    required this.newsService,
    required this.reelService,
    required this.chatService,
    required this.notificationService,
    required this.advertService,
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
      ],
      child: Consumer<AuthService>(
        builder: (context, auth, _) {
          return MaterialApp(
            title: 'Lagos Konnect',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: auth.isAuthenticated ? const MainPage() : const LoginPage(),
            routes: {
              '/home': (_) => const MainPage(),
              '/login': (_) => const LoginPage(),
              '/register': (_) => const RegisterPage(),
            },
          );
        },
      ),
    );
  }
}
