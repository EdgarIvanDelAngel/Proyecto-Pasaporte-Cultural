import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../widgets/empty_state_view.dart';
import 'profile_controller.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: Obx(() {
        final active = controller.user.value;
        if (active == null) {
          return const EmptyStateView(
            icon: Icons.person_off_outlined,
            title: 'Sin usuario activo',
            description: 'Inicia sesión para consultar tu perfil cultural.',
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(22.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Theme.of(context).colorScheme.primary
                            .withValues(alpha: 0.12),
                        child: Icon(
                          active.isEditor
                              ? Icons.admin_panel_settings
                              : Icons.person,
                          size: 44,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        active.name,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${active.role.label} · ${active.accessCredential}',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      const Divider(height: 30),
                      _ProfileStatRow(
                        icon: Icons.confirmation_number_outlined,
                        label: 'Visitas totales registradas',
                        value: '${controller.totalVisits.value}',
                      ),
                      _ProfileStatRow(
                        icon: Icons.museum_outlined,
                        label: 'Lugares distintos visitados',
                        value: '${controller.distinctPlaces.value}',
                      ),
                      _ProfileStatRow(
                        icon: Icons.favorite_outline,
                        label: 'Lugares en favoritos',
                        value: '${controller.favoritesCount.value}',
                      ),
                      const SizedBox(height: 20),
                      if (active.isEditor) ...[
                        OutlinedButton.icon(
                          onPressed: () async {
                            await Get.toNamed(AppRoutes.admin);
                            controller.loadProfile();
                          },
                          icon: const Icon(Icons.admin_panel_settings_outlined),
                          label: const Text('Ir a Administración'),
                        ),
                        const SizedBox(height: 10),
                      ],
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.red.shade700,
                        ),
                        onPressed: controller.logout,
                        icon: const Icon(Icons.logout),
                        label: const Text('Cerrar sesión'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _ProfileStatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileStatRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(label),
      trailing: Text(
        value,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}
