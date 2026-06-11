import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';

class RegisterVendedoraPage extends HookConsumerWidget {
  const RegisterVendedoraPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final nombreCtrl = useTextEditingController();
    final celularCtrl = useTextEditingController();
    final correoCtrl = useTextEditingController();
    final passCtrl = useTextEditingController();
    final tiendaCtrl = useTextEditingController();
    final whatsappCtrl = useTextEditingController();
    final auth = ref.watch(authProvider);

    ref.listen(authProvider, (_, next) {
      if (next.isAuthenticated) context.go('/vendedora');
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [AppColors.gradientStart, AppColors.gradientEnd]),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => context.go('/bienvenida'),
                      child: Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                        child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Icon(Icons.storefront_rounded, size: 48, color: Colors.white),
                    const SizedBox(height: 12),
                    const Text('Crear cuenta\nVendedora', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white, height: 1.2)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                child: Form(
                  key: formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      AppTextField(
                        controller: nombreCtrl,
                        label: 'Nombre completo *',
                        hint: 'María Quispe',
                        prefixIcon: Icons.person_outline_rounded,
                        textInputAction: TextInputAction.next,
                        validator: (v) => v!.isEmpty ? 'Requerido' : null,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: celularCtrl,
                        label: 'Número de celular *',
                        hint: '9XXXXXXXX',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        validator: (v) => v!.length < 9 ? 'Celular inválido' : null,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: correoCtrl,
                        label: 'Correo electrónico *',
                        hint: 'maria@email.com',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: (v) => !v!.contains('@') ? 'Correo inválido' : null,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: whatsappCtrl,
                        label: 'WhatsApp *',
                        hint: '9XXXXXXXX',
                        prefixIcon: Icons.chat_outlined,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        validator: (v) => v!.length < 9 ? 'WhatsApp inválido' : null,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: tiendaCtrl,
                        label: 'Nombre de tu tienda',
                        hint: 'Verduras María',
                        prefixIcon: Icons.store_outlined,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: passCtrl,
                        label: 'Contraseña *',
                        hint: '••••••••',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        validator: (v) => (v?.length ?? 0) < 6 ? 'Mínimo 6 caracteres' : null,
                      ),
                      if (auth.error != null) ...[
                        const SizedBox(height: 12),
                        _ErrorBanner(auth.error!),
                      ],
                      const SizedBox(height: 28),
                      AppButton(
                        label: 'Crear cuenta',
                        isLoading: auth.isLoading,
                        icon: Icons.check_rounded,
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            ref.read(authProvider.notifier).registrarVendedora(
                              nombre: nombreCtrl.text.trim(),
                              celular: celularCtrl.text.trim(),
                              correo: correoCtrl.text.trim(),
                              password: passCtrl.text,
                              whatsapp: whatsappCtrl.text.trim(),
                              nombreTienda: tiendaCtrl.text.trim().isEmpty ? null : tiendaCtrl.text.trim(),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('¿Ya tienes cuenta?', style: TextStyle(color: AppColors.textSecondary)),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => context.go('/login?rol=vendedora'),
                            child: const Text('Inicia sesión', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner(this.msg);
  final String msg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: AppRadius.card),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(msg, style: const TextStyle(color: AppColors.error, fontSize: 13))),
        ],
      ),
    );
  }
}
