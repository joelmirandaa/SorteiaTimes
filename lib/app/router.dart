import 'package:go_router/go_router.dart';

import '../features/import_list/presentation/home_page.dart';
import '../features/import_list/presentation/review_page.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const review = '/revisar';
}

/// Cria o router do app. Uma instância por [SorteiaTimeApp].
GoRouter createRouter() => GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(path: AppRoutes.home, builder: (_, _) => const HomePage()),
    GoRoute(path: AppRoutes.review, builder: (_, _) => const ReviewPage()),
  ],
);
