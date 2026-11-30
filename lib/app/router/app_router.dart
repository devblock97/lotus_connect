import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lotus_connect/features/auth/presentation/views/login_screen.dart';
import 'package:lotus_connect/features/chat/presentation/views/conversation_list_view.dart';
import 'package:lotus_connect/features/chill/presentation/view/create_chill_screen.dart';
import 'package:lotus_connect/features/contacts/presentation/views/contacts_screen.dart';
import 'package:lotus_connect/features/home/presentation/view/create_post_screen.dart';
import 'package:lotus_connect/features/home/presentation/view/create_story_screen.dart';
import 'package:lotus_connect/features/home/presentation/view/home_screen.dart';
import 'package:lotus_connect/features/livestream/presentation/views/go_live_screen.dart';
import 'package:lotus_connect/features/livestream/presentation/views/livestream_explore_screen.dart';
import 'package:lotus_connect/features/profile/presentation/views/profile_screen.dart';
import 'package:lotus_connect/features/settings/application/settings_notifier.dart';
import 'package:lotus_connect/features/settings/presentation/views/settings_screen.dart';
import 'package:lotus_connect/main_shell_screen.dart';

/// Central router configuration using GoRouter.
class AppRouter {
  const AppRouter._();

  static const String home = '/';
  static const String login = '/login';
  static const String conversations = '/conversations';
  static const String settings = '/settings';
  static const String profile = '/profile';
  static const String contacts = '/contacts';
  static const String chat = '/chats';
  static const String createPost = '/create-post';
  static const String createStory = '/create-story';
  static const String createChill = '/create-chill';
  static const String livestreams = '/livestreams';
  static const String goLive = '/go-live';
}

/// Global provider exposing the reactive GoRouter configuration.
final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(settingsNotifierProvider);

  return GoRouter(
    initialLocation: AppRouter.home,
    redirect: (context, state) {
      final isAuth = notifier.settings.accessToken.isNotEmpty;
      final goingToAuth = state.matchedLocation == AppRouter.login;

      // Force redirection to Login if no access token exists in local SQLite
      if (!isAuth && !goingToAuth) {
        return AppRouter.login;
      }
      // Redirect authenticated users away from Login screen
      if (isAuth && goingToAuth) {
        return AppRouter.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRouter.home,
        builder: (BuildContext context, GoRouterState state) =>
            const MainShellScreen(),
      ),
      GoRoute(
        path: AppRouter.login,
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: AppRouter.home,
        builder: (BuildContext context, GoRouterState state) =>
            const HomeScreen(),
      ),
      GoRoute(
        path: AppRouter.conversations,
        builder: (BuildContext context, GoRouterState state) =>
            const ConversationListView(),
      ),
      GoRoute(
        path: AppRouter.settings,
        builder: (BuildContext context, GoRouterState state) =>
            const SettingsScreen(),
      ),
      GoRoute(
        path: AppRouter.profile,
        builder: (BuildContext context, GoRouterState state) =>
            const ProfileScreen(),
      ),
      GoRoute(
        path: '${AppRouter.profile}/:userId',
        builder: (BuildContext context, GoRouterState state) => ProfileScreen(
          userId: state.pathParameters['userId'],
        ),
      ),
      GoRoute(
        path: AppRouter.contacts,
        builder: (BuildContext context, GoRouterState state) =>
            const ContactsScreen(),
      ),
      GoRoute(
        path: AppRouter.createPost,
        builder: (BuildContext context, GoRouterState state) =>
            const CreatePostScreen(),
      ),
      GoRoute(
        path: AppRouter.createStory,
        builder: (BuildContext context, GoRouterState state) =>
            const CreateStoryScreen(),
      ),
      GoRoute(
        path: AppRouter.createChill,
        builder: (BuildContext context, GoRouterState state) =>
            const CreateChillScreen(),
      ),
      GoRoute(
        path: AppRouter.livestreams,
        builder: (BuildContext context, GoRouterState state) =>
            const LiveStreamExploreScreen(),
      ),
      GoRoute(
        path: AppRouter.goLive,
        builder: (BuildContext context, GoRouterState state) =>
            const GoLiveScreen(),
      ),
      // GoRoute(
      //   path: AppRouter.chat,
      //   builder: (BuildContext context, GoRouterState state) {
      //     final c = state.extra
      //     final conversation = Conversation(
      //       id: id,
      //       title: title,
      //       createdAt: createdAt,
      //       updatedAt: updatedAt,
      //     );
      //     return ChatScreen(conversation: conversation);
      //   },
      // ),
    ],
  );
});
