import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/cart_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/models/comprador_model.dart';
import '../../../../data/remote/api_client.dart';
import '../../../shared/presentation/pages/change_password_page.dart';
import '../../../shared/presentation/pages/notifications_page.dart';
import 'buyer_addresses_page.dart';
import 'buyer_edit_profile_page.dart';
import 'buyer_orders_page.dart';

final _perfilCompradorProvider = FutureProvider.autoDispose<CompradorModel>((ref) async {
  final res = await api.get('/compradores/perfil');
  return CompradorModel.fromJson(res.data as Map<String, dynamic>);
});

class BuyerProfilePage extends HookConsumerWidget {
  const BuyerProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final perfilAsync = ref.watch(_perfilCompradorProvider);
    final isUploading = useState(false);

    Future<void> pickAndUploadFoto() async {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1080,
        maxHeight: 1080,
      );
      if (picked == null) return;
      isUploading.value = true;
      try {
        final formData = FormData.fromMap({
          'foto': await MultipartFile.fromFile(picked.path, filename: 'perfil.jpg'),
        });
        await api.postUpload('/compradores/perfil/foto', data: formData);
        ref.invalidate(_perfilCompradorProvider);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(parseApiError(e)), backgroundColor: AppColors.error),
          );
        }
      } finally {
        isUploading.value = false;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Mi perfil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          children: [
            // ── Header verde unificado (era azul) ─────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.gradientDark, AppColors.gradientStart, AppColors.gradientEnd],
                  stops: [0.0, 0.5, 1.0],
                ),
                borderRadius: AppRadius.card,
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: pickAndUploadFoto,
                    child: Stack(
                      children: [
                        perfilAsync.when(
                          loading: () => const CircleAvatar(
                            radius: 42,
                            backgroundColor: Colors.white24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          ),
                          error: (_, _) =>
                              _AvatarFallback(inicial: auth.nombreCompleto ?? 'C'),
                          data: (perfil) => perfil.fotoPerfil != null
                              ? CircleAvatar(
                                  radius: 42,
                                  backgroundColor: Colors.white24,
                                  child: ClipOval(
                                    child: CachedNetworkImage(
                                      imageUrl: '$baseUrl${perfil.fotoPerfil}',
                                      width: 84,
                                      height: 84,
                                      fit: BoxFit.cover,
                                      placeholder: (_, _) => const CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                      errorWidget: (_, _, _) =>
                                          _AvatarFallback(inicial: auth.nombreCompleto ?? 'C'),
                                    ),
                                  ),
                                )
                              : _AvatarFallback(inicial: auth.nombreCompleto ?? 'C'),
                        ),
                        if (isUploading.value)
                          const Positioned.fill(
                            child: CircleAvatar(
                              radius: 42,
                              backgroundColor: Colors.black38,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            ),
                          ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.primary, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt_rounded,
                                size: 14, color: AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    auth.nombreCompleto ?? '',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: const Text(
                      '🛒 Comprador',
                      style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Toca la foto para cambiarla',
                    style: TextStyle(fontSize: 11, color: Colors.white54),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Menú de opciones ────────────────────────────────────
            _Item(
              icon: Icons.person_outline_rounded,
              label: 'Editar perfil',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BuyerEditProfilePage()),
              ),
            ),
            _Item(
              icon: Icons.location_on_outlined,
              label: 'Mis direcciones',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BuyerAddressesPage()),
              ),
            ),
            _Item(
              icon: Icons.receipt_long_outlined,
              label: 'Mis pedidos',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BuyerOrdersPage()),
              ),
            ),
            _Item(
              icon: Icons.notifications_outlined,
              label: 'Notificaciones',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsPage()),
              ),
            ),
            _Item(
              icon: Icons.lock_outline_rounded,
              label: 'Cambiar contraseña',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChangePasswordPage()),
              ),
            ),
            _Item(icon: Icons.help_outline_rounded, label: 'Ayuda y soporte', onTap: () {}),
            const SizedBox(height: 8),
            _Item(
              icon: Icons.logout_rounded,
              label: 'Cerrar sesión',
              color: AppColors.error,
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
                    title: const Text('Cerrar sesión'),
                    content: const Text('¿Seguro que quieres salir?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Salir',
                            style: TextStyle(color: AppColors.error)),
                      ),
                    ],
                  ),
                );
                if (confirm == true && context.mounted) {
                  ref.read(cartProvider.notifier).clearCart();
                  await ref.read(authProvider.notifier).logout();
                  if (context.mounted) context.go('/bienvenida');
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback({required this.inicial});
  final String inicial;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 42,
      backgroundColor: Colors.white.withValues(alpha: 0.2),
      child: Text(
        inicial.substring(0, 1).toUpperCase(),
        style: const TextStyle(
            fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textPrimary;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border, width: 0.5),
        boxShadow: [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: (color ?? AppColors.primary).withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(icon, color: c, size: 20),
        ),
        title: Text(
          label,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c),
        ),
        trailing: Icon(Icons.chevron_right_rounded,
            color: c.withValues(alpha: 0.4), size: 20),
      ),
    );
  }
}
