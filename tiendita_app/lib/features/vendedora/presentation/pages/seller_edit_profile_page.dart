import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/models/vendedora_model.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/app_text_field.dart';

final _perfilVendedoraProvider = FutureProvider.autoDispose<VendedoraModel>((ref) async {
  final res = await api.get('/vendedoras/perfil');
  return VendedoraModel.fromJson(res.data);
});

class SellerEditProfilePage extends HookConsumerWidget {
  const SellerEditProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfilAsync = ref.watch(_perfilVendedoraProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Información de mi tienda')),
      body: perfilAsync.when(
        loading: () => const AppLoading(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (perfil) => _Form(perfil: perfil, onSaved: () => ref.invalidate(_perfilVendedoraProvider)),
      ),
    );
  }
}

class _Form extends HookConsumerWidget {
  const _Form({required this.perfil, required this.onSaved});
  final VendedoraModel perfil;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nombreCtrl = useTextEditingController(text: perfil.nombreCompleto);
    final whatsappCtrl = useTextEditingController(text: perfil.whatsappNumero);
    final nombreTiendaCtrl = useTextEditingController(text: perfil.nombreTienda);
    final descCtrl = useTextEditingController(text: perfil.descripcionTienda);
    final direccionCtrl = useTextEditingController(text: perfil.direccionTienda);
    final horarioAperCtrl = useTextEditingController(text: perfil.horarioApertura);
    final horarioCierreCtrl = useTextEditingController(text: perfil.horarioCierre);
    final isLoading = useState(false);
    final error = useState<String?>(null);

    Future<void> guardar() async {
      isLoading.value = true;
      error.value = null;
      try {
        await api.put('/vendedoras/perfil', data: {
          if (nombreCtrl.text.trim().isNotEmpty) 'nombre_completo': nombreCtrl.text.trim(),
          if (whatsappCtrl.text.trim().isNotEmpty) 'whatsapp_numero': whatsappCtrl.text.trim(),
          if (nombreTiendaCtrl.text.trim().isNotEmpty) 'nombre_tienda': nombreTiendaCtrl.text.trim(),
          if (descCtrl.text.trim().isNotEmpty) 'descripcion_tienda': descCtrl.text.trim(),
          if (direccionCtrl.text.trim().isNotEmpty) 'direccion_tienda': direccionCtrl.text.trim(),
          if (horarioAperCtrl.text.trim().isNotEmpty) 'horario_apertura': horarioAperCtrl.text.trim(),
          if (horarioCierreCtrl.text.trim().isNotEmpty) 'horario_cierre': horarioCierreCtrl.text.trim(),
        });
        onSaved();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Perfil actualizado'), backgroundColor: AppColors.primary),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        error.value = 'Error al guardar. Intenta de nuevo.';
      } finally {
        isLoading.value = false;
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.primaryLight,
                  child: Text(
                    perfil.nombreCompleto.substring(0, 1).toUpperCase(),
                    style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _Section(title: 'Datos personales'),
          AppTextField(controller: nombreCtrl, label: 'Nombre completo', prefixIcon: Icons.person_outline_rounded),
          const SizedBox(height: 12),
          AppTextField(controller: whatsappCtrl, label: 'WhatsApp', hint: '9XXXXXXXX', prefixIcon: Icons.chat_rounded, keyboardType: TextInputType.phone),
          const SizedBox(height: 20),
          _Section(title: 'Datos de la tienda'),
          AppTextField(controller: nombreTiendaCtrl, label: 'Nombre de la tienda', hint: 'Ej. Verduras María', prefixIcon: Icons.storefront_outlined),
          const SizedBox(height: 12),
          AppTextField(controller: descCtrl, label: 'Descripción', hint: 'Describe tu tienda...', maxLines: 3),
          const SizedBox(height: 12),
          AppTextField(controller: direccionCtrl, label: 'Dirección', prefixIcon: Icons.location_on_outlined),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: AppTextField(controller: horarioAperCtrl, label: 'Apertura', hint: '07:00', prefixIcon: Icons.schedule_rounded)),
            const SizedBox(width: 12),
            Expanded(child: AppTextField(controller: horarioCierreCtrl, label: 'Cierre', hint: '18:00', prefixIcon: Icons.schedule_rounded)),
          ]),
          if (error.value != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: AppRadius.card),
              child: Text(error.value!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
            ),
          ],
          const SizedBox(height: 28),
          AppButton(label: 'Guardar cambios', icon: Icons.check_rounded, isLoading: isLoading.value, onPressed: guardar),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
    );
  }
}
