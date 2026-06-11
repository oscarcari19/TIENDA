import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/empty_state.dart';

class _DireccionItem {
  _DireccionItem({required this.id, required this.alias, required this.direccion, this.referencia, this.esDefault = false});
  final String id;
  final String alias;
  final String direccion;
  final String? referencia;
  final bool esDefault;

  factory _DireccionItem.fromJson(Map<String, dynamic> j) => _DireccionItem(
        id: j['id'],
        alias: j['alias'],
        direccion: j['direccion'],
        referencia: j['referencia'],
        esDefault: j['es_default'] ?? false,
      );
}

final _direccionesProvider = FutureProvider.autoDispose<List<_DireccionItem>>((ref) async {
  final res = await api.get('/compradores/direcciones');
  return (res.data as List).map((j) => _DireccionItem.fromJson(j as Map<String, dynamic>)).toList();
});

class BuyerAddressesPage extends HookConsumerWidget {
  const BuyerAddressesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final direccionesAsync = ref.watch(_direccionesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mis direcciones'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () async {
              await showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => _AddAddressSheet(onSaved: () => ref.invalidate(_direccionesProvider)),
              );
            },
          ),
        ],
      ),
      body: direccionesAsync.when(
        loading: () => const AppLoading(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (lista) {
          if (lista.isEmpty) {
            return EmptyState(
              title: 'Sin direcciones guardadas',
              subtitle: 'Agrega una dirección para tus pedidos',
              icon: Icons.location_on_outlined,
              actionLabel: 'Agregar dirección',
              onAction: () async {
                await showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => _AddAddressSheet(onSaved: () => ref.invalidate(_direccionesProvider)),
                );
              },
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            itemCount: lista.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _AddressTile(
              item: lista[i],
              onDelete: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Eliminar dirección'),
                    content: Text('¿Eliminar "${lista[i].alias}"?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Eliminar', style: TextStyle(color: AppColors.error)),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await api.delete('/compradores/direcciones/${lista[i].id}');
                  ref.invalidate(_direccionesProvider);
                }
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () async {
          await showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => _AddAddressSheet(onSaved: () => ref.invalidate(_direccionesProvider)),
          );
        },
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Nueva dirección', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _AddressTile extends StatelessWidget {
  const _AddressTile({required this.item, required this.onDelete});
  final _DireccionItem item;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(
          color: item.esDefault ? AppColors.primary : AppColors.border,
          width: item.esDefault ? 1.5 : 0.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: item.esDefault ? AppColors.primaryLight : AppColors.borderLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.location_on_rounded,
              color: item.esDefault ? AppColors.primary : AppColors.textSecondary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(item.alias, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    if (item.esDefault) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(AppRadius.full)),
                        child: const Text('Principal', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.primary)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(item.direccion, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                if (item.referencia != null) ...[
                  const SizedBox(height: 2),
                  Text(item.referencia!, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 20),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _AddAddressSheet extends HookConsumerWidget {
  const _AddAddressSheet({required this.onSaved});
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final aliasCtrl = useTextEditingController();
    final direccionCtrl = useTextEditingController();
    final refCtrl = useTextEditingController();
    final esDefault = useState(false);
    final isLoading = useState(false);

    Future<void> guardar() async {
      if (!formKey.currentState!.validate()) return;
      isLoading.value = true;
      try {
        await api.post('/compradores/direcciones', data: {
          'alias': aliasCtrl.text.trim(),
          'direccion': direccionCtrl.text.trim(),
          'referencia': refCtrl.text.trim().isEmpty ? null : refCtrl.text.trim(),
          'es_default': esDefault.value,
        });
        onSaved();
        if (context.mounted) Navigator.pop(context);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(parseApiError(e)), backgroundColor: AppColors.error),
          );
        }
      } finally {
        isLoading.value = false;
      }
    }

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppRadius.xxl),
            topRight: Radius.circular(AppRadius.xxl),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(AppSpacing.pagePadding, 12, AppSpacing.pagePadding, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            const Text('Nueva dirección', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 20),
            Form(
              key: formKey,
              child: Column(
                children: [
                  AppTextField(
                    controller: aliasCtrl,
                    label: 'Nombre / Alias *',
                    hint: 'Ej. Casa, Trabajo, Mamá',
                    prefixIcon: Icons.label_outline_rounded,
                    textInputAction: TextInputAction.next,
                    validator: (v) => v!.isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: direccionCtrl,
                    label: 'Dirección completa *',
                    hint: 'Ej. Jr. Lima 456, Puno',
                    prefixIcon: Icons.location_on_outlined,
                    textInputAction: TextInputAction.next,
                    validator: (v) => v!.isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: refCtrl,
                    label: 'Referencia (opcional)',
                    hint: 'Ej. Frente al parque, casa azul',
                    prefixIcon: Icons.info_outline_rounded,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => esDefault.value = !esDefault.value,
                    child: Row(
                      children: [
                        Checkbox(
                          value: esDefault.value,
                          onChanged: (v) => esDefault.value = v ?? false,
                          activeColor: AppColors.primary,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        const Text('Usar como dirección principal', style: TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppButton(label: 'Guardar dirección', icon: Icons.check_rounded, isLoading: isLoading.value, onPressed: guardar),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
