import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../widgets/challenge_progress_card.dart';
import '../../widgets/empty_state_view.dart';
import 'home_controller.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  Future<void> _navigateAndRefresh(
    HomeController controller,
    String route,
  ) async {
    await Get.toNamed(route);
    controller.refreshSummary();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pasaporte Cultural'),
        actions: [
          IconButton(
            tooltip: 'Mi perfil',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => _navigateAndRefresh(controller, AppRoutes.profile),
          ),
        ],
      ),
      body: Obx(() {
        final user = controller.currentUser.value;
        if (user == null) {
          return const EmptyStateView(
            icon: Icons.lock_outline,
            title: 'Sin sesión activa',
            description: 'Inicia sesión para consultar tu Pasaporte Cultural.',
          );
        }

        return RefreshIndicator(
          onRefresh: () async => controller.refreshSummary(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      color: Theme.of(context).colorScheme.primary,
                      child: Padding(
                        padding: const EdgeInsets.all(18.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.2,
                              ),
                              child: Icon(
                                user.isEditor
                                    ? Icons.admin_panel_settings
                                    : Icons.explore,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hola, ${user.name}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Rol: ${user.role.label} · ${user.accessCredential}',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryMetricTile(
                            icon: Icons.verified_outlined,
                            color: Colors.teal.shade700,
                            label: 'Lugares distintos visitados',
                            value: '${controller.distinctVisitedCount.value}',
                            onTap: () => _navigateAndRefresh(
                              controller,
                              AppRoutes.passport,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SummaryMetricTile(
                            icon: Icons.favorite_outline,
                            color: Colors.red.shade700,
                            label: 'Lugares favoritos',
                            value: '${controller.favoritesCount.value}',
                            onTap: () => _navigateAndRefresh(
                              controller,
                              AppRoutes.favorites,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Explorar y gestionar',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _QuickActionChip(
                          icon: Icons.museum_outlined,
                          label: 'Catálogo de lugares',
                          onTap: () =>
                              _navigateAndRefresh(controller, AppRoutes.places),
                        ),
                        _QuickActionChip(
                          icon: Icons.qr_code_2,
                          label: 'Registrar visita',
                          onTap: () => _navigateAndRefresh(
                            controller,
                            AppRoutes.checkin,
                          ),
                        ),
                        _QuickActionChip(
                          icon: Icons.book_outlined,
                          label: 'Mi pasaporte',
                          onTap: () => _navigateAndRefresh(
                            controller,
                            AppRoutes.passport,
                          ),
                        ),
                        _QuickActionChip(
                          icon: Icons.favorite_border,
                          label: 'Favoritos',
                          onTap: () => _navigateAndRefresh(
                            controller,
                            AppRoutes.favorites,
                          ),
                        ),
                        _QuickActionChip(
                          icon: Icons.emoji_events_outlined,
                          label: 'Retos',
                          onTap: () => _navigateAndRefresh(
                            controller,
                            AppRoutes.challenges,
                          ),
                        ),
                        _QuickActionChip(
                          icon: Icons.person_outline,
                          label: 'Perfil',
                          onTap: () => _navigateAndRefresh(
                            controller,
                            AppRoutes.profile,
                          ),
                        ),
                        if (user.isEditor)
                          _QuickActionChip(
                            icon: Icons.admin_panel_settings_outlined,
                            label: 'Administración',
                            highlighted: true,
                            onTap: () => _navigateAndRefresh(
                              controller,
                              AppRoutes.admin,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Retos activos',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () => _navigateAndRefresh(
                            controller,
                            AppRoutes.challenges,
                          ),
                          child: const Text('Ver todos'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (controller.activeChallenges.isEmpty)
                      const EmptyStateView(
                        icon: Icons.emoji_events_outlined,
                        title: 'Sin retos activos',
                        description: 'Actualmente no hay retos vigentes en el calendario cultural.',
                      )
                    else
                      ...controller.activeChallenges.map(
                        (item) => ChallengeProgressCard(item: item),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _SummaryMetricTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _SummaryMetricTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(
        icon,
        size: 18,
        color: highlighted
            ? Colors.white
            : Theme.of(context).colorScheme.primary,
      ),
      backgroundColor: highlighted
          ? Theme.of(context).colorScheme.secondary
          : Colors.white,
      labelStyle: TextStyle(
        color: highlighted ? Colors.white : Colors.black87,
        fontWeight: FontWeight.w600,
      ),
      label: Text(label),
      onPressed: onTap,
    );
  }
}
