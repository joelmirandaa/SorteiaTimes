import 'package:go_router/go_router.dart';

import '../features/draw/presentation/draw_setup_page.dart';
import '../features/history/presentation/history_detail_page.dart';
import '../features/import_list/presentation/home_page.dart';
import '../features/import_list/presentation/review_page.dart';
import '../features/pelada/presentation/pelada_page.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const review = '/revisar';
  static const drawSetup = '/sorteio';
  static const pelada = '/pelada';
  static const history = '/historico';
  static String historyDetail(String id) => '$history/$id';
}

/// Cria o router do app. Uma instância por [SorteiaTimeApp].
GoRouter createRouter() => GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(path: AppRoutes.home, builder: (_, _) => const HomePage()),
    GoRoute(path: AppRoutes.review, builder: (_, _) => const ReviewPage()),
    GoRoute(
      path: AppRoutes.drawSetup,
      builder: (_, _) => const DrawSetupPage(),
    ),
    GoRoute(path: AppRoutes.pelada, builder: (_, _) => const PeladaPage()),
    GoRoute(
      path: '${AppRoutes.history}/:id',
      builder: (_, state) => HistoryDetailPage(id: state.pathParameters['id']!),
    ),
  ],
);
