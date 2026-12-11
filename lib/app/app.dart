import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'theme/app_theme.dart';

class SorteiaTimeApp extends StatefulWidget {
  const SorteiaTimeApp({super.key});

  @override
  State<SorteiaTimeApp> createState() => _SorteiaTimeAppState();
}

class _SorteiaTimeAppState extends State<SorteiaTimeApp> {
  late final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SorteiaTime',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: _router,
    );
  }
}
