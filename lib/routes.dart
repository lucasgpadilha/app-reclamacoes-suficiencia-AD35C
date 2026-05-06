import 'package:go_router/go_router.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/solicitations_page.dart';

class Routes {
  static const login = '/';
  static const register = '/register';
  static const solicitations = '/solicitations';
}

final appRouter = GoRouter(
  initialLocation: Routes.login,
  routes: [
    GoRoute(
      path: Routes.login,
      name: 'login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: Routes.register,
      name: 'register',
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: Routes.solicitations,
      name: 'solicitations',
      builder: (context, state) => const SolicitationsPage(),
    ),
  ],
);
