import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/favorite_provider.dart';
import 'screens/home_screen.dart';
import 'router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // async main 사용 시 필수

  final favoriteProvider = FavoriteProvider();
  await favoriteProvider.loadFavorites(); // 앱 시작 전 찜 목록 로드

  runApp(
    ChangeNotifierProvider(
      create: (_) => favoriteProvider,
      // ChangeNotifierProvider = Spring의 ApplicationContext
      // 이 아래 모든 Widget에서 FavoriteProvider에 접근 가능
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MovieSearch',
      debugShowCheckedModeBanner: false,
      routerConfig: AppRouter.router,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1A1A2E),
        colorScheme: ColorScheme.dark(
          primary: Colors.amber,
          secondary: Colors.amber.shade700,
        ),
      ),
    );
  }
}
