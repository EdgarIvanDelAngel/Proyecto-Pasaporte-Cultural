import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../widgets/cultural_badge.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/place_artwork_header.dart';
import 'places_controller.dart';

class PlaceDetailView extends StatelessWidget {
  const PlaceDetailView({super.key});

  String? _resolvePlaceId() {
    final arg = Get.arguments;
    if (arg is String && arg.trim().isNotEmpty) return arg.trim();
    final param = Get.parameters['id'];
    if (param != null && param.trim().isNotEmpty) return param.trim();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PlacesController>();
    final placeId = _resolvePlaceId();

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del Lugar')),
      body: Obx(() {
        final place = placeId == null ? null : controller.getPlaceById(placeId);
        if (place == null) {
          return const EmptyStateView(
            icon: Icons.location_off_outlined,
            title: 'Lugar no encontrado',
            description:
                'No fue posible localizar la información de este espacio.',
          );
        }

        final isFav = controller.isFavorite(place.id);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PlaceArtworkHeader(place: place),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      CategoryBadge(category: place.category),
                      StatusBadge(isActive: place.isActive),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Acerca del espacio',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(place.description),
                          const Divider(height: 24),
                          _InfoRow(
                            icon: Icons.location_city_outlined,
                            label: 'Municipio',
                            value: place.municipality,
                          ),
                          const SizedBox(height: 8),
                          _InfoRow(
                            icon: Icons.place_outlined,
                            label: 'Dirección',
                            value: place.address,
                          ),
                          const SizedBox(height: 8),
                          _InfoRow(
                            icon: Icons.schedule_outlined,
                            label: 'Horario',
                            value: place.schedule,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final added = await controller.toggleFavorite(
                              place.id,
                            );
                            if (added != null && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    added
                                        ? 'Guardado en tus favoritos.'
                                        : 'Eliminado de tus favoritos.',
                                  ),
                                ),
                              );
                            }
                          },
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? Colors.red.shade600 : null,
                          ),
                          label: Text(
                            isFav ? 'Quitar favorito' : 'Guardar favorito',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: place.isActive
                              ? () => Get.toNamed(
                                  AppRoutes.checkin,
                                  arguments: place.id,
                                )
                              : null,
                          icon: const Icon(Icons.qr_code_2),
                          label: const Text('Registrar visita'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade700),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium,
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
