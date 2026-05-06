import 'package:go_router/go_router.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/solicitations_page.dart';
import 'pages/new_solicitation_page.dart';
import 'pages/solicitation_detail_page.dart';

class Routes {
  static const login = '/';
  static const register = '/register';
  static const solicitations = '/solicitations';
  static const newSolicitation = '/solicitations/new';
  static const solicitationDetail = '/solicitations/detail';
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
    GoRoute(
      path: Routes.newSolicitation,
      name: 'new-solicitation',
      builder: (context, state) => const NewSolicitationPage(),
    ),
    GoRoute(
      path: Routes.solicitationDetail,
      name: 'solicitation-detail',
      builder: (context, state) {
        final id = state.extra as String;
        return SolicitationDetailPage(solicitationId: id);
      },
    ),
  ],
);
