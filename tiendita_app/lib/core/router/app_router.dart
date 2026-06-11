import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_vendedora_page.dart';
import '../../features/auth/presentation/pages/register_comprador_page.dart';
import '../../features/vendedora/presentation/pages/seller_main_page.dart';
import '../../features/comprador/presentation/pages/buyer_main_page.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/shared/presentation/pages/notifications_page.dart';

// Rutas que no requieren autenticación
const _publicRoutes = ['/bienvenida', '/login', '/registro'];

final routerProvider = Provider<GoRouter>((ref) {
  final listenable = _AuthListenable(ref);
  ref.onDispose(listenable.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: listenable,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final location = state.uri.path;

      // Mientras se restaura la sesión, quedarse en splash
      if (auth.status == AuthStatus.unknown) {
        return location == '/' ? null : '/';
      }

      // Sin sesión: permitir rutas públicas, redirigir el resto a bienvenida
      if (auth.status == AuthStatus.unauthenticated) {
        if (location == '/' || _publicRoutes.any((r) => location.startsWith(r))) {
          return location == '/' ? '/bienvenida' : null;
        }
        return '/bienvenida';
      }

      // Con sesión: redirigir desde rutas públicas/splash a la pantalla del rol
      if (auth.status == AuthStatus.authenticated) {
        final isPublic = location == '/' || _publicRoutes.any((r) => location.startsWith(r));
        if (isPublic) {
          return switch (auth.rol) {
            'vendedora' => '/vendedora',
            'comprador' => '/comprador',
            'admin' => '/admin',
            _ => '/bienvenida',
          };
        }
      }

      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashPage()),
      GoRoute(path: '/bienvenida', builder: (context, state) => const WelcomePage()),
      GoRoute(
        path: '/login',
        builder: (context, state) =>
            LoginPage(rol: state.uri.queryParameters['rol'] ?? 'comprador'),
      ),
      GoRoute(
        path: '/registro',
        builder: (context, state) {
          final rol = state.uri.queryParameters['rol'] ?? 'comprador';
          return rol == 'vendedora' ? const RegisterVendedoraPage() : const RegisterCompradorPage();
        },
      ),
      GoRoute(path: '/vendedora', builder: (context, state) => const SellerMainPage()),
      GoRoute(path: '/comprador', builder: (context, state) => const BuyerMainPage()),
      GoRoute(path: '/admin', builder: (context, state) => const AdminDashboardPage()),
      GoRoute(path: '/notificaciones', builder: (context, state) => const NotificationsPage()),
    ],
  );
});

// ChangeNotifier que se activa cuando AuthState cambia — dispara re-evaluación del redirect
class _AuthListenable extends ChangeNotifier {
  _AuthListenable(Ref ref) {
    _sub = ref.listen<AuthState>(authProvider, (_, _) => notifyListeners());
  }

  late final ProviderSubscription<AuthState> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}
