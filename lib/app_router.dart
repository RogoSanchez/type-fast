import 'package:go_router/go_router.dart';
import 'package:type_fast/features/history/presentation/screens/history_screen.dart';
import 'package:type_fast/l10n/l10n.dart';

import 'app_shell.dart';
import 'core/legal/legal_links.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/legal_webview_screen.dart';
import 'features/auth/presentation/screens/sign_up_screen.dart';
import 'features/basta/presentation/screens/basta_screen.dart';
import 'features/duel/presentation/screens/duel_screen.dart';
import 'features/feedback/presentation/screens/feedback_screen.dart';
import 'features/matchmaking/domain/entities/game_mode.dart';
import 'features/matchmaking/application/practice_config.dart';
import 'features/matchmaking/presentation/screens/create_room_screen.dart';
import 'features/matchmaking/presentation/screens/home_screen.dart';
import 'features/matchmaking/presentation/screens/join_room_screen.dart';
import 'features/matchmaking/presentation/screens/lobby_screen.dart';
import 'features/matchmaking/presentation/screens/practice_config_screen.dart';
import 'features/matchmaking/presentation/screens/practice_result_screen.dart';
import 'features/matchmaking/presentation/screens/room_entry_screen.dart';
import 'features/offline/presentation/screens/lan_create_screen.dart';
import 'features/offline/presentation/screens/lan_discover_screen.dart';
import 'features/offline/presentation/screens/lan_game_screen.dart';
import 'features/offline/presentation/screens/lan_lobby_screen.dart';
import 'features/offline/presentation/screens/lan_result_screen.dart';
import 'features/offline/presentation/screens/offline_entry_screen.dart';
import 'features/profile/presentation/screens/avatar_picker_screen.dart';
import 'features/profile/presentation/screens/global_stats_screen.dart';
import 'features/profile/presentation/screens/profile_screen.dart';
import 'features/profile/presentation/screens/settings_screen.dart';
import 'features/splash/presentation/screens/splash_screen.dart';
import 'features/sprint/presentation/screens/result_screen.dart';
import 'features/sprint/presentation/screens/sprint_screen.dart';

/// Router de la app (T5): splash + shell con bottom nav de 3 tabs.
///
/// Estructura:
/// - Pantallas full-screen (login, room-entry, create, join, lobby, sprint,
///   duel, result, settings, avatar, stats) como rutas top-level → el bottom
///   nav NO aparece ahí.
/// - El shell (`/`) agrupa las 3 ramas del bottom nav: Home / Historial /
///   Perfil. Cada rama conserva su propio Navigator (indexedStack), así que el
///   estado de cada tab se mantiene al alternar.
final appRouter = GoRouter(
  initialLocation: '/splash',
  // `context.go('/')` (p. ej. "Volver al menú" de sprint/duel/result o el
  // redirect de LoginScreen con sesión activa) cae en la rama inicial del
  // shell. Las rutas top-level no pueden colgar directamente de `/`.
  redirect: (context, state) {
    if (state.matchedLocation == '/') return '/home';
    return null;
  },
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (context, state) => const SignUpScreen()),
    GoRoute(
      path: '/terms',
      builder: (context, state) => LegalWebViewScreen(
        url: LegalLinks.kTermsUrl,
        title: context.l10n.authLoginTermsLinkLabel,
      ),
    ),
    GoRoute(
      path: '/privacy',
      builder: (context, state) => LegalWebViewScreen(
        url: LegalLinks.kPrivacyUrl,
        title: context.l10n.authLoginPrivacyLinkLabel,
      ),
    ),
    // ─────────────────────────────────────────────────────────────────────
    // Modo offline (LAN local, sin backend).
    // ─────────────────────────────────────────────────────────────────────
    GoRoute(path: '/offline', builder: (context, state) => const OfflineEntryScreen()),
    GoRoute(
      path: '/offline/create',
      builder: (context, state) =>
          LanCreateScreen(mode: state.extra as GameMode?),
    ),
    GoRoute(
      path: '/offline/discover',
      builder: (context, state) =>
          LanDiscoverScreen(mode: state.extra as GameMode?),
    ),
    GoRoute(
      path: '/offline/lobby',
      builder: (context, state) => const LanLobbyScreen(),
    ),
    GoRoute(
      path: '/offline/game',
      builder: (context, state) => const LanGameScreen(),
    ),
    GoRoute(
      path: '/offline/result',
      builder: (context, state) => const LanResultScreen(),
    ),
    // ─────────────────────────────────────────────────────────────────────
    // Shell con bottom nav (Home / Historial / Perfil).
    // ─────────────────────────────────────────────────────────────────────
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/history',
              builder: (context, state) => const HistoryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
    // ─────────────────────────────────────────────────────────────────────
    // Flujo de salas (full-screen, fuera del shell).
    // ─────────────────────────────────────────────────────────────────────
    GoRoute(
      path: '/room-entry',
      builder: (context, state) =>
          RoomEntryScreen(mode: state.extra as GameMode?),
    ),
    GoRoute(
      path: '/room-entry/create',
      builder: (context, state) =>
          CreateRoomScreen(mode: state.extra as GameMode?),
    ),
    GoRoute(
      path: '/room-entry/join',
      builder: (context, state) =>
          JoinRoomScreen(mode: state.extra as GameMode?),
    ),
    GoRoute(
      path: '/lobby/:roomId',
      builder: (context, state) => LobbyScreen(
        roomId: state.pathParameters['roomId'] ?? state.extra as String?,
      ),
    ),
    GoRoute(
      path: '/lobby/:roomId/edit',
      builder: (context, state) =>
          CreateRoomScreen(editingRoomId: state.pathParameters['roomId']!),
    ),
    // ─────────────────────────────────────────────────────────────────────
    // Práctica (un jugador, sin red): config → juego → resultado.
    // ─────────────────────────────────────────────────────────────────────
    GoRoute(
      path: '/practice/config',
      builder: (context, state) =>
          PracticeConfigScreen(mode: state.extra as GameMode?),
    ),
    GoRoute(
      path: '/practice',
      builder: (context, state) {
        final args = state.extra is PracticeRouteArgs
            ? state.extra as PracticeRouteArgs
            : null;
        final mode = args?.mode ?? state.extra as GameMode? ?? GameMode.sprint;
        final cfg = args?.config ?? PracticeConfig.forMode(mode);
        return switch (mode) {
          GameMode.duel => DuelScreen(practice: true, practiceConfig: cfg),
          GameMode.basta => BastaScreen(practice: true, practiceConfig: cfg),
          GameMode.sprint => SprintScreen(practice: true, practiceConfig: cfg),
        };
      },
    ),
    GoRoute(
      path: '/practice-result',
      builder: (context, state) =>
          PracticeResultScreen(args: state.extra as PracticeRouteArgs?),
    ),
    // ─────────────────────────────────────────────────────────────────────
    // Partidas y resultado.
    // ─────────────────────────────────────────────────────────────────────
    GoRoute(path: '/sprint', builder: (context, state) => const SprintScreen()),
    GoRoute(path: '/duel', builder: (context, state) => const DuelScreen()),
    GoRoute(path: '/basta', builder: (context, state) => const BastaScreen()),
    GoRoute(path: '/result', builder: (context, state) => const ResultScreen()),
    // ─────────────────────────────────────────────────────────────────────
    // Submenús del perfil (full-screen, fuera del shell).
    // ─────────────────────────────────────────────────────────────────────
    GoRoute(
      path: '/profile/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/profile/feedback',
      builder: (context, state) => const FeedbackScreen(),
    ),
    GoRoute(
      path: '/profile/avatar',
      builder: (context, state) => const AvatarPickerScreen(),
    ),
    GoRoute(
      path: '/profile/stats',
      builder: (context, state) => const GlobalStatsScreen(),
    ),
  ],
);
