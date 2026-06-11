import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';

class SellerDeliveryPage extends HookWidget {
  const SellerDeliveryPage({super.key, required this.pedidoId, required this.numeroPedido});

  final String pedidoId;
  final String numeroPedido;

  @override
  Widget build(BuildContext context) {
    final fecha = useState<DateTime?>(null);
    final horaInicio = useState<TimeOfDay?>(null);
    final horaFin = useState<TimeOfDay?>(null);
    final repartidorCtrl = useTextEditingController();
    final isLoading = useState(false);
    final error = useState<String?>(null);

    Future<void> guardar() async {
      if (fecha.value == null || horaInicio.value == null || horaFin.value == null) {
        error.value = 'Completa fecha y horario de entrega';
        return;
      }
      isLoading.value = true;
      error.value = null;
      try {
        await api.put('/pedidos/$pedidoId/delivery', data: {
          'fecha_entrega_prog': DateFormat('yyyy-MM-dd').format(fecha.value!),
          'hora_inicio': _formatTime(horaInicio.value!),
          'hora_fin': _formatTime(horaFin.value!),
          'repartidor_nombre': repartidorCtrl.text.trim().isEmpty ? null : repartidorCtrl.text.trim(),
        });
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Delivery programado correctamente'), backgroundColor: AppColors.primary),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        error.value = 'Error al guardar. Intenta de nuevo.';
      } finally {
        isLoading.value = false;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('Delivery — $numeroPedido')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: AppRadius.card),
              child: const Row(children: [
                Icon(Icons.delivery_dining_rounded, color: AppColors.primary),
                SizedBox(width: 10),
                Expanded(child: Text('Programa la fecha, hora y repartidor para este pedido', style: TextStyle(fontSize: 13, color: AppColors.primary))),
              ]),
            ),
            const SizedBox(height: 20),
            const Text('Fecha de entrega *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 1)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                  builder: (ctx, child) => Theme(
                    data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)),
                    child: child!,
                  ),
                );
                if (picked != null) fecha.value = picked;
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: AppRadius.input,
                  border: Border.all(color: fecha.value != null ? AppColors.primary : AppColors.border, width: fecha.value != null ? 1.5 : 0.5),
                ),
                child: Row(children: [
                  Icon(Icons.calendar_today_rounded, size: 18, color: fecha.value != null ? AppColors.primary : AppColors.textSecondary),
                  const SizedBox(width: 10),
                  Text(
                    fecha.value != null ? DateFormat('EEEE, d MMMM yyyy', 'es').format(fecha.value!) : 'Seleccionar fecha',
                    style: TextStyle(fontSize: 14, color: fecha.value != null ? AppColors.textPrimary : AppColors.textSecondary),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Hora inicio *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      _TimePicker(
                        time: horaInicio.value,
                        label: 'Inicio',
                        onPick: (t) => horaInicio.value = t,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Hora fin *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      _TimePicker(
                        time: horaFin.value,
                        label: 'Fin',
                        onPick: (t) => horaFin.value = t,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: repartidorCtrl,
              label: 'Nombre del repartidor (opcional)',
              hint: 'Ej. Juan Quispe',
              prefixIcon: Icons.delivery_dining_outlined,
            ),
            if (error.value != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: AppRadius.card),
                child: Text(error.value!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
              ),
            ],
            const SizedBox(height: 28),
            AppButton(
              label: 'Guardar programación',
              icon: Icons.check_rounded,
              isLoading: isLoading.value,
              onPressed: guardar,
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';
}

class _TimePicker extends StatelessWidget {
  const _TimePicker({required this.time, required this.label, required this.onPick});
  final TimeOfDay? time;
  final String label;
  final ValueChanged<TimeOfDay> onPick;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: time ?? const TimeOfDay(hour: 8, minute: 0),
          builder: (ctx, child) => Theme(
            data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)),
            child: child!,
          ),
        );
        if (picked != null) onPick(picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.borderLight,
          borderRadius: AppRadius.input,
          border: Border.all(color: time != null ? AppColors.primary : AppColors.border, width: time != null ? 1.5 : 0.5),
        ),
        child: Row(children: [
          Icon(Icons.access_time_rounded, size: 16, color: time != null ? AppColors.primary : AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(
            time != null ? time!.format(context) : label,
            style: TextStyle(fontSize: 13, color: time != null ? AppColors.textPrimary : AppColors.textSecondary),
          ),
        ]),
      ),
    );
  }
}
