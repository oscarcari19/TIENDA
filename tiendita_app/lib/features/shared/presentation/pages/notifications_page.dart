import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/models/notificacion_model.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/empty_state.dart';

final _notificacionesProvider = FutureProvider.autoDispose<List<NotificacionModel>>((ref) async {
  final res = await api.get('/notificaciones');
  return (res.data as List).map((j) => NotificacionModel.fromJson(j)).toList();
});

class NotificationsPage extends HookConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notisAsync = ref.watch(_notificacionesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notificaciones'),
        actions: [
          if (notisAsync.value?.any((n) => !n.leida) == true)
            TextButton(
              onPressed: () async {
                await api.put('/notificaciones/leer-todas');
                ref.invalidate(_notificacionesProvider);
              },
              child: const Text('Marcar todas', style: TextStyle(color: AppColors.primary, fontSize: 12)),
            ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => ref.invalidate(_notificacionesProvider),
        child: notisAsync.when(
          loading: () => const AppLoading(),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (notis) => notis.isEmpty
              ? const EmptyState(
                  title: 'Sin notificaciones',
                  subtitle: 'Aquí verás tus notificaciones',
                  icon: Icons.notifications_none_rounded,
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.pagePadding),
                  itemCount: notis.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _NotifTile(
                    notif: notis[i],
                    onTap: () async {
                      if (!notis[i].leida) {
                        await api.put('/notificaciones/${notis[i].id}/leer');
                        ref.invalidate(_notificacionesProvider);
                      }
                    },
                  ),
                ),
        ),
      ),
    );
  }
}

class _NotifTile extends StatelessWidget {
  const _NotifTile({required this.notif, required this.onTap});
  final NotificacionModel notif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: notif.leida ? AppColors.surface : AppColors.primaryLight,
          borderRadius: AppRadius.card,
          border: Border.all(color: notif.leida ? AppColors.border : AppColors.primary.withValues(alpha: 0.3), width: 0.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: notif.leida ? AppColors.borderLight : AppColors.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                notif.leida ? Icons.notifications_rounded : Icons.notifications_active_rounded,
                size: 18,
                color: notif.leida ? AppColors.textSecondary : AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notif.titulo,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: notif.leida ? FontWeight.w500 : FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (!notif.leida)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(notif.cuerpo, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('d MMM · HH:mm', 'es').format(notif.creadoEn.toLocal()),
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
