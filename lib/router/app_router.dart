import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../layout/app_layout.dart';
import '../pages/home_page.dart';
import '../pages/monitor_page.dart';
import '../pages/ai_cam_page.dart';
import '../pages/agro_book_page.dart';
import '../pages/agro_mart_page.dart';
import '../pages/farmer_chat_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppLayout(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomePage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/monitor',
              builder: (context, state) => const MonitorPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/ai-cam',
              builder: (context, state) => const AiCamPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/agro-book',
              builder: (context, state) => const AgroBookPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/agro-mart',
              builder: (context, state) => const AgroMartPage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/chat',
      builder: (context, state) => const FarmerChatScreen(),
    ),
  ],
);
