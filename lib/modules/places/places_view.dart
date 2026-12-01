import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/cultural_category.dart';
import '../../routes/app_routes.dart';
import '../../widgets/cultural_badge.dart';
import '../../widgets/empty_state_view.dart';
import 'places_controller.dart';

class PlacesView extends StatefulWidget {
  const PlacesView({super.key});

  @override
  State<PlacesView> createState() => _PlacesViewState();
}

class _PlacesViewState extends State<PlacesView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PlacesController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de Lugares'),
        actions: [
          IconButton(
            tooltip: 'Ver favoritos',
            icon: const Icon(Icons.favorite_outline),
            onPressed: () async {
              await Get.toNamed(AppRoutes.favorites);
              controller.refreshCatalog();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: controller.updateSearch,
                  decoration: InputDecoration(
                    hintText: 'Buscar espacio cultural por nombre...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: Obx(
                      () => controller.searchText.value.isNotEmpty
                          ? IconButton(
                              tooltip: 'Limpiar búsqueda',
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                controller.updateSearch('');
                              },
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Obx(
                  () => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: const Text('Todas'),
                            selected: controller.selectedCategory.value == null,
                            onSelected: (_) => controller.updateCategory(null),
                          ),
                        ),
                        ...CulturalCategory.values.map(
                          (cat) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(cat.label),
                              selected:
                                  controller.selectedCategory.value == cat,
                              onSelected: (_) => controller.updateCategory(cat),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => Row(
                    children: [
                      const Icon(Icons.location_city_outlined, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String?>(
                            isExpanded: true,
                            value: controller.selectedMunicipality.value,
                            hint: const Text('Todos los municipios'),
                            items: [
                              const DropdownMenuItem<String?>(
                                value: null,
                                child: Text('Todos los municipios'),
                              ),
                              ...controller.municipalities.map(
                                (m) => DropdownMenuItem<String?>(
                                  value: m,
                                  child: Text(m),
                                ),
                              ),
                            ],
                            onChanged: controller.updateMunicipality,
                          ),
                        ),
                      ),
                      Text(
                        '${controller.places.length} resultado(s)',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Obx(() {
              if (controller.places.isEmpty) {
                return EmptyStateView(
                  icon: Icons.search_off_outlined,
                  title: 'No se encontraron lugares',
                  description: 'No hay espacios culturales activos que coincidan con tu búsqueda o filtros.',
                  actionLabel: 'Restablecer filtros',
                  onAction: () {
                    _searchController.clear();
                    controller.clearFilters();
                  },
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: controller.places.length,
                itemBuilder: (context, index) {
                  final place = controller.places[index];
                  final isFav = controller.isFavorite(place.id);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: place.category.color.withValues(
                          alpha: 0.14,
                        ),
                        child: Icon(
                          place.category.icon,
                          color: place.category.color,
                        ),
                      ),
                      title: Text(
                        place.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            CategoryBadge(category: place.category),
                            Text(
                              place.municipality,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: isFav
                            ? 'Quitar de favoritos'
                            : 'Agregar a favoritos',
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? Colors.red.shade600 : Colors.grey,
                        ),
                        onPressed: () async {
                          final added = await controller.toggleFavorite(
                            place.id,
                          );
                          if (added != null && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  added
                                      ? '"${place.name}" agregado a favoritos.'
                                      : '"${place.name}" eliminado de favoritos.',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                      ),
                      onTap: () async {
                        await Get.toNamed(
                          AppRoutes.placeDetail,
                          arguments: place.id,
                        );
                        controller.refreshCatalog();
                      },
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
