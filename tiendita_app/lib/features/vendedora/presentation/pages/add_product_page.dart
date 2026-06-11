import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/models/producto_model.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';

class AddProductPage extends HookWidget {
  const AddProductPage({super.key, this.producto});

  final ProductoModel? producto;

  @override
  Widget build(BuildContext context) {
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final nombreCtrl = useTextEditingController(text: producto?.nombre);
    final precioCtrl = useTextEditingController(text: producto?.precio.toString());
    final stockCtrl =
        useTextEditingController(text: producto?.stockDisponible.toString());
    final descCtrl = useTextEditingController(text: producto?.descripcion);
    final unidad = useState(producto?.unidad ?? 'kg');
    final isLoading = useState(false);
    final error = useState<String?>(null);
    final imagenFile = useState<XFile?>(null);

    Future<void> pickImage() async {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1080,
        maxHeight: 1080,
      );
      if (picked != null) imagenFile.value = picked;
    }

    Future<void> guardar() async {
      if (!formKey.currentState!.validate()) return;
      isLoading.value = true;
      error.value = null;
      try {
        final data = {
          'nombre': nombreCtrl.text.trim(),
          'precio': double.parse(precioCtrl.text),
          'stock_disponible':
              double.parse(stockCtrl.text.isEmpty ? '0' : stockCtrl.text),
          'descripcion':
              descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
          'unidad': unidad.value,
        };
        String productoId;
        if (producto != null) {
          await api.put('/productos/${producto!.id}', data: data);
          productoId = producto!.id;
        } else {
          final res = await api.post('/productos', data: data);
          productoId = (res.data as Map<String, dynamic>)['id'] as String;
        }
        if (imagenFile.value != null) {
          final formData = FormData.fromMap({
            'foto': await MultipartFile.fromFile(
              imagenFile.value!.path,
              filename: 'foto.jpg',
            ),
          });
          await api.postUpload('/productos/$productoId/foto', data: formData);
        }
        if (context.mounted) Navigator.pop(context, true);
      } catch (e) {
        error.value = parseApiError(e);
      } finally {
        isLoading.value = false;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
          title: Text(producto != null ? 'Editar producto' : 'Nuevo producto')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: pickImage,
                child: Container(
                  width: double.infinity,
                  height: 160,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: AppRadius.card,
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _ImagePreview(
                    localFile: imagenFile.value,
                    networkUrl: producto?.fotoUrl != null
                        ? '$baseUrl${producto!.fotoUrl}'
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: nombreCtrl,
                label: 'Nombre del producto *',
                hint: 'Ej. Tomate fresco',
                prefixIcon: Icons.eco_outlined,
                textInputAction: TextInputAction.next,
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: precioCtrl,
                      label: 'Precio (S/) *',
                      hint: '0.00',
                      prefixIcon: Icons.payments_outlined,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      textInputAction: TextInputAction.next,
                      validator: (v) => v!.isEmpty ? 'Requerido' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Unidad',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                              color: AppColors.borderLight,
                              borderRadius: AppRadius.input),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: unidad.value,
                              isExpanded: true,
                              items: ['kg', 'unidad', 'litro', 'manojo', 'gramo']
                                  .map((u) =>
                                      DropdownMenuItem(value: u, child: Text(u)))
                                  .toList(),
                              onChanged: (v) => unidad.value = v!,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: stockCtrl,
                label: 'Stock disponible',
                hint: '0',
                prefixIcon: Icons.inventory_2_outlined,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: descCtrl,
                label: 'Descripción (opcional)',
                hint: 'Describe tu producto...',
                maxLines: 3,
                textInputAction: TextInputAction.done,
              ),
              if (error.value != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: AppRadius.card),
                  child: Text(error.value!,
                      style:
                          const TextStyle(color: AppColors.error, fontSize: 13)),
                ),
              ],
              const SizedBox(height: 28),
              AppButton(
                label: producto != null ? 'Guardar cambios' : 'Publicar producto',
                icon: Icons.check_rounded,
                isLoading: isLoading.value,
                onPressed: guardar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({this.localFile, this.networkUrl});
  final XFile? localFile;
  final String? networkUrl;

  @override
  Widget build(BuildContext context) {
    if (localFile != null) {
      return Image.file(File(localFile!.path),
          fit: BoxFit.cover, width: double.infinity);
    }
    if (networkUrl != null) {
      return CachedNetworkImage(
        imageUrl: networkUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        placeholder: (_, _) => const _Placeholder(),
        errorWidget: (_, _, _) => const _Placeholder(),
      );
    }
    return const _Placeholder();
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.camera_alt_outlined, size: 36, color: AppColors.primary),
        SizedBox(height: 8),
        Text('Agregar foto',
            style: TextStyle(
                color: AppColors.primary, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
