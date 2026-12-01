import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../widgets/cultural_badge.dart';
import '../../widgets/empty_state_view.dart';
import 'favorites_controller.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FavoritesController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mis Favoritos')),
      body: Obx(() {
        if (controller.favorites.isEmpty) {
          return EmptyStateView(
            icon: Icons.favorite_border,
            title: 'Aún no tienes favoritos',
            description: 'Explora el catálogo y marca tus museos, galerías o centros culturales preferidos.',
            actionLabel: 'Explorar lugares',
            onAction: () => Get.toNamed(AppRoutes.places),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: controller.favorites.length,
          itemBuilder: (context, index) {
            final place = controller.favorites[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: place.category.color.withValues(alpha: 0.14),
                  child: Icon(place.category.icon, color: place.category.color),
                ),
                title: Text(
                  place.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      CategoryBadge(category: place.category),
                      if (!place.isActive) const StatusBadge(isActive: false),
                    ],
                  ),
                ),
                trailing: IconButton(
                  tooltip: 'Quitar de favoritos',
                  icon: Icon(Icons.favorite, color: Colors.red.shade600),
                  onPressed: () async {
                    await controller.removeFavorite(place.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '"${place.name}" eliminado de favoritos.',
                          ),
                        ),
                      );
                    }
                  },
                ),
                onTap: () async {
                  await Get.toNamed(AppRoutes.placeDetail, arguments: place.id);
                  controller.loadFavorites();
                },
              ),
            );
          },
        );
      }),
    );
  }
}
