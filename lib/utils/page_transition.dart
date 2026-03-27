import 'package:flutter/material.dart';

// 페이드 전환 — 화면이 서서히 나타남
Route fadeRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (_, __, ___) => page,
    transitionDuration: const Duration(milliseconds: 400),
    transitionsBuilder: (_, animation, __, child) {
      return FadeTransition(
        opacity: animation, // animation 값 0.0 → 1.0 으로 자동 증가
        child: child,
      );
    },
  );
}

// 아래서 위로 슬라이드 전환 — 상세 화면용
Route slideUpRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (_, __, ___) => page,
    transitionDuration: const Duration(milliseconds: 350),
    transitionsBuilder: (_, animation, __, child) {
      final tween = Tween(
        begin: const Offset(0.0, 0.3), // 아래에서 30% 위치에서 시작
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic)); // 자연스러운 감속

      return SlideTransition(
        position: animation.drive(tween),
        child: FadeTransition(
          // 슬라이드 + 페이드 동시에
          opacity: animation,
          child: child,
        ),
      );
    },
  );
}
