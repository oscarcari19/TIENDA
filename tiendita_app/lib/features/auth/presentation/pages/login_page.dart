import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_text_field.dart';

class LoginPage extends HookConsumerWidget {
  const LoginPage({super.key, required this.rol});

  final String rol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final celularCtrl = useTextEditingController();
    final passCtrl = useTextEditingController();
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final auth = ref.watch(authProvider);
    final meta = _rolMeta(rol);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Wave header ──────────────────────────────────────────
            ClipPath(
              clipper: _BottomWaveClipper(),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [meta.colorDeep, meta.color, meta.colorLight],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
                padding: const EdgeInsets.only(bottom: 60),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Column(
                      children: [
                        // Botón volver
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () => context.go('/bienvenida'),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Logo circular
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.18),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(12),
                          child: ClipOval(
                            child: Image.asset(
                              'logo.png',
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.storefront_rounded,
                                size: 52,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Título
                        const Text(
                          'Iniciar sesión',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Subtítulo con emoji del rol
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Text(
                            '${meta.emoji}  Como ${meta.label}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── Formulario ───────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                4,
                AppSpacing.pagePadding,
                AppSpacing.pagePadding,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Campo celular / correo
                    _FieldLabel(
                      label: rol == 'admin' ? 'Correo electrónico' : 'Número de celular',
                    ),
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: celularCtrl,
                      hint: rol == 'admin' ? 'admin@micaserita.pe' : '9XXXXXXXX',
                      prefixIcon: rol == 'admin'
                          ? Icons.email_outlined
                          : Icons.phone_android_rounded,
                      keyboardType: rol == 'admin'
                          ? TextInputType.emailAddress
                          : TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: (v) => v!.isEmpty ? 'Campo requerido' : null,
                    ),

                    const SizedBox(height: 18),

                    // Campo contraseña
                    const _FieldLabel(label: 'Contraseña'),
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: passCtrl,
                      hint: '••••••••',
                      prefixIcon: Icons.lock_outline_rounded,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      validator: (v) =>
                          (v?.length ?? 0) < 4 ? 'Mínimo 4 caracteres' : null,
                    ),

                    // ¿Olvidaste tu contraseña?
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Recuperación de contraseña — próximamente'),
                            backgroundColor: AppColors.primaryDark,
                          ),
                        ),
                        child: const Text(
                          '¿Olvidaste tu contraseña?',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    // Error banner
                    if (auth.error != null) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.errorLight,
                          borderRadius: AppRadius.card,
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline_rounded,
                                color: AppColors.error, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                auth.error!,
                                style: const TextStyle(
                                  color: AppColors.error,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    // Botón principal — gradiente verde
                    _GradientButton(
                      label: 'Iniciar sesión',
                      isLoading: auth.isLoading,
                      color: meta.color,
                      colorDeep: meta.colorDeep,
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          ref.read(authProvider.notifier).login(
                                celular: celularCtrl.text.trim(),
                                password: passCtrl.text,
                                rol: rol,
                              );
                        }
                      },
                    ),

                    const SizedBox(height: 20),

                    // Divisor — o —
                    Row(
                      children: [
                        Expanded(
                          child: Container(height: 0.5, color: AppColors.border),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            'o',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(height: 0.5, color: AppColors.border),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Botón Google (UI solo — próximamente)
                    _GoogleButton(
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Inicio con Google — próximamente'),
                          backgroundColor: AppColors.primaryDark,
                        ),
                      ),
                    ),

                    // Registro
                    if (rol != 'admin') ...[
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            '¿No tienes cuenta?',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => context.go('/registro?rol=$rol'),
                            child: Text(
                              'Regístrate',
                              style: TextStyle(
                                color: meta.color,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Wave clipper ──────────────────────────────────────────────────────

class _BottomWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 48);
    path.quadraticBezierTo(
      size.width * 0.25, size.height,
      size.width * 0.5, size.height - 20,
    );
    path.quadraticBezierTo(
      size.width * 0.75, size.height - 44,
      size.width, size.height - 32,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

// ── Etiqueta de campo ─────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }
}

// ── Botón con gradiente verde ─────────────────────────────────────────

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.onPressed,
    required this.isLoading,
    required this.color,
    required this.colorDeep,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isLoading;
  final Color color;
  final Color colorDeep;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colorDeep, color],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: AppRadius.button,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.button,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: AppRadius.button,
          splashColor: Colors.white.withValues(alpha: 0.2),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.login_rounded, color: Colors.white, size: 20),
                      SizedBox(width: 10),
                      Text(
                        'Iniciar sesión',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// ── Botón Google ──────────────────────────────────────────────────────

class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.button,
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.button,
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppRadius.button,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // G de Google con colores
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(shape: BoxShape.circle),
                child: const Text(
                  'G',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4285F4),
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Continuar con Google',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Metadatos de rol ──────────────────────────────────────────────────

class _Meta {
  const _Meta({
    required this.label,
    required this.emoji,
    required this.color,
    required this.colorDeep,
    required this.colorLight,
  });
  final String label;
  final String emoji;
  final Color color;
  final Color colorDeep;
  final Color colorLight;
}

_Meta _rolMeta(String rol) => switch (rol) {
      'vendedora' => const _Meta(
          label: 'Vendedora',
          emoji: '👩‍🌾',
          color: AppColors.primary,
          colorDeep: AppColors.gradientDark,
          colorLight: AppColors.secondary,
        ),
      'admin' => const _Meta(
          label: 'Administrador',
          emoji: '⚙️',
          color: AppColors.primaryDark,
          colorDeep: AppColors.primaryDeep,
          colorLight: AppColors.primary,
        ),
      _ => const _Meta(
          label: 'Comprador',
          emoji: '🛒',
          color: AppColors.primaryDark,
          colorDeep: AppColors.primaryDeep,
          colorLight: AppColors.primary,
        ),
    };
