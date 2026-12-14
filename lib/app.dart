import 'package:dynamic_color/dynamic_color.dart';
import 'package:en_denki/app_info.dart';
import 'package:en_denki/data/models.dart';
import 'package:en_denki/providers.dart';
import 'package:en_denki/ui/bill_detail_page.dart';
import 'package:en_denki/ui/dashboard_page.dart';
import 'package:en_denki/ui/history_page.dart';
import 'package:en_denki/ui/home_shell.dart';
import 'package:en_denki/ui/log_page.dart';
import 'package:en_denki/ui/login_page.dart';
import 'package:en_denki/ui/news_page.dart';
import 'package:en_denki/ui/settings_page.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app.g.dart';

const _seedColor = Color(0xFFF2A900);

abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const dashboard = '/';
  static const history = '/history';
  static const news = '/news';
  static const settings = '/settings';
  static const logs = '/logs';
  static String bill(String key) => '/bill/$key';
}

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final auth = ValueNotifier<AsyncValue<Credentials?>>(const AsyncLoading());
  ref
    ..onDispose(auth.dispose)
    ..listen(
      authProvider,
      (_, next) => auth.value = next,
      fireImmediately: true,
    );

  return GoRouter(
    initialLocation: AppRoutes.dashboard,
    refreshListenable: auth,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final current = auth.value;
      if (current.isLoading && !current.hasValue) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }
      if (current.value == null) {
        return location == AppRoutes.login ? null : AppRoutes.login;
      }
      if (location == AppRoutes.login || location == AppRoutes.splash) {
        return AppRoutes.dashboard;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          for (final (path, page) in const [
            (AppRoutes.dashboard, DashboardPage()),
            (AppRoutes.history, HistoryPage()),
            (AppRoutes.news, NewsPage()),
            (AppRoutes.settings, SettingsPage()),
          ])
            StatefulShellBranch(
              routes: [GoRoute(path: path, builder: (context, state) => page)],
            ),
        ],
      ),
      GoRoute(
        path: AppRoutes.logs,
        builder: (context, state) => const LogPage(),
      ),
      GoRoute(
        path: '/bill/:key',
        builder: (context, state) => BillDetailPage(initialKey: state.pathParameters['key']!),
      ),
    ],
  );
}

class EnDenkiApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(billWatcherSyncProvider);
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));

    // Android 12 以降は壁紙の色 (Material You) に合わせる。
    return DynamicColorBuilder(
      builder: (light, dark) => MaterialApp.router(
        title: appName,
        debugShowCheckedModeBanner: false,
        routerConfig: ref.watch(routerProvider),
        themeMode: themeMode,
        theme: _theme(light?.primary, Brightness.light),
        darkTheme: _theme(dark?.primary, Brightness.dark),
        locale: const Locale('ja'),
        supportedLocales: const [Locale('ja')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
      ),
    );
  }
}

ThemeData _theme(Color? dynamicSeed, Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: dynamicSeed ?? _seedColor,
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
