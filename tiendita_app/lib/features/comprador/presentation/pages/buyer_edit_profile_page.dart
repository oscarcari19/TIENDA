import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/models/comprador_model.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/app_text_field.dart';

final _perfilCompradorProvider = FutureProvider.autoDispose<CompradorModel>((ref) async {
  final res = await api.get('/compradores/perfil');
  return CompradorModel.fromJson(res.data);
});

class BuyerEditProfilePage extends HookConsumerWidget {
  const BuyerEditProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfilAsync = ref.watch(_perfilCompradorProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Editar perfil')),
      body: perfilAsync.when(
        loading: () => const AppLoading(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (perfil) => _Form(perfil: perfil, onSaved: () => ref.invalidate(_perfilCompradorProvider)),
      ),
    );
  }
}

class _Form extends HookWidget {
  const _Form({required this.perfil, required this.onSaved});
  final CompradorModel perfil;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context) {
    final nombreCtrl = useTextEditingController(text: perfil.nombreCompleto);
    final correoCtrl = useTextEditingController(text: perfil.correo);
    final whatsappCtrl = useTextEditingController(text: perfil.whatsappNumero);
    final direccionCtrl = useTextEditingController(text: perfil.direccionDefault);
    final referenciaCtrl = useTextEditingController(text: perfil.referenciaDefault);
    final isLoading = useState(false);
    final error = useState<String?>(null);

    Future<void> guardar() async {
      isLoading.value = true;
      error.value = null;
      try {
        await api.put('/compradores/perfil', data: {
          if (nombreCtrl.text.trim().isNotEmpty) 'nombre_completo': nombreCtrl.text.trim(),
          if (correoCtrl.text.trim().isNotEmpty) 'correo': correoCtrl.text.trim(),
          if (whatsappCtrl.text.trim().isNotEmpty) 'whatsapp_numero': whatsappCtrl.text.trim(),
          if (direccionCtrl.text.trim().isNotEmpty) 'direccion_default': direccionCtrl.text.trim(),
          if (referenciaCtrl.text.trim().isNotEmpty) 'referencia_default': referenciaCtrl.text.trim(),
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
        children: [
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: const Color(0xFFDEEBFF),
              child: Text(
                perfil.nombreCompleto.substring(0, 1).toUpperCase(),
                style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: Color(0xFF2563EB)),
              ),
            ),
          ),
          const SizedBox(height: 24),
          AppTextField(controller: nombreCtrl, label: 'Nombre completo *', prefixIcon: Icons.person_outline_rounded),
          const SizedBox(height: 12),
          AppTextField(controller: correoCtrl, label: 'Correo electrónico', hint: 'correo@ejemplo.com', prefixIcon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 12),
          AppTextField(controller: whatsappCtrl, label: 'WhatsApp', hint: '9XXXXXXXX', prefixIcon: Icons.chat_rounded, keyboardType: TextInputType.phone),
          const SizedBox(height: 12),
          AppTextField(controller: direccionCtrl, label: 'Dirección principal', hint: 'Jr. Lima 123', prefixIcon: Icons.home_outlined),
          const SizedBox(height: 12),
          AppTextField(controller: referenciaCtrl, label: 'Referencia', hint: 'Casa azul, al lado del parque', prefixIcon: Icons.info_outline),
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
