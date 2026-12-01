import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/challenge_progress_card.dart';
import '../../widgets/empty_state_view.dart';
import 'challenges_controller.dart';

class ChallengesView extends StatelessWidget {
  const ChallengesView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ChallengesController>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Retos Culturales'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Activos'),
              Tab(text: 'Finalizados'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Obx(() {
              if (controller.activeChallenges.isEmpty) {
                return const EmptyStateView(
                  icon: Icons.emoji_events_outlined,
                  title: 'No hay retos activos',
                  description: 'Cuando el equipo editorial publique nuevos retos vigentes aparecerán aquí.',
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: controller.activeChallenges.length,
                itemBuilder: (_, index) => ChallengeProgressCard(
                  item: controller.activeChallenges[index],
                ),
              );
            }),
            Obx(() {
              if (controller.finishedChallenges.isEmpty) {
                return const EmptyStateView(
                  icon: Icons.history_outlined,
                  title: 'No hay retos finalizados',
                  description: 'Los retos concluidos o desactivados se mostrarán en esta sección.',
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: controller.finishedChallenges.length,
                itemBuilder: (_, index) => ChallengeProgressCard(
                  item: controller.finishedChallenges[index],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
