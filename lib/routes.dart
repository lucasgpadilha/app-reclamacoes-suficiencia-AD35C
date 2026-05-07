import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'models/solicitation.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/solicitations_page.dart';
import 'pages/new_solicitation_page.dart';
import 'pages/solicitation_detail_page.dart';
import 'pages/edit_solicitation_page.dart';

class Routes {
  static const login = '/';
  static const register = '/register';
  static const solicitations = '/solicitations';
  static const newSolicitation = '/solicitations/new';
  static const solicitationDetail = '/solicitations/detail';
  static const editSolicitation = '/solicitations/edit';
}

final appRouter = GoRouter(
  initialLocation: Routes.login,
  redirect: (context, state) {
    final session = Supabase.instance.client.auth.currentSession;
    final loggedIn = session != null;
    final goingToLogin = state.matchedLocation == Routes.login;
    final goingToRegister = state.matchedLocation == Routes.register;

    // se ta logado e tentando ir pro login ou register, manda pra lista
    if (loggedIn && (goingToLogin || goingToRegister)) {
      return Routes.solicitations;
    }

    // se nao ta logado e tentando acessar area protegida
    if (!loggedIn && !goingToLogin && !goingToRegister) {
      return Routes.login;
    }

    return null;
  },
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
    GoRoute(
      path: Routes.editSolicitation,
      name: 'edit-solicitation',
      builder: (context, state) {
        final solicitation = state.extra as Solicitation;
        return EditSolicitationPage(solicitation: solicitation);
      },
    ),
  ],
);
