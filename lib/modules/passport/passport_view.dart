import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/date_helper.dart';
import '../../routes/app_routes.dart';
import '../../widgets/cultural_badge.dart';
import '../../widgets/empty_state_view.dart';
import 'passport_controller.dart';

class PassportView extends StatelessWidget {
  const PassportView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PassportController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Pasaporte'),
        actions: [
          IconButton(
            tooltip: 'Registrar nueva visita',
            icon: const Icon(Icons.qr_code_2),
            onPressed: () async {
              await Get.toNamed(AppRoutes.checkin);
              controller.loadVisits();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Colors.white,
            child: Obx(
              () => Row(
                children: [
                  const Icon(Icons.calendar_month_outlined, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String?>(
                        isExpanded: true,
                        value: controller.selectedMonth.value,
                        hint: const Text('Todos los meses'),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Todos los meses'),
                          ),
                          ...controller.availableMonths.map(
                            (month) => DropdownMenuItem<String?>(
                              value: month,
                              child: Text(DateHelper.formatMonthKey(month)),
                            ),
                          ),
                        ],
                        onChanged: controller.selectMonth,
                      ),
                    ),
                  ),
                  Text(
                    '${controller.visits.length} visita(s)',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Obx(() {
              if (controller.visits.isEmpty) {
                return EmptyStateView(
                  icon: Icons.book_outlined,
                  title: controller.selectedMonth.value == null
                      ? 'Tu pasaporte aún está vacío'
                      : 'Sin visitas en este mes',
                  description: controller.selectedMonth.value == null
                      ? 'Registra tu primera visita con el código de un espacio cultural para coleccionar sellos.'
                      : 'No hay visitas registradas en el periodo seleccionado.',
                  actionLabel: controller.selectedMonth.value == null
                      ? 'Registrar visita'
                      : 'Ver todos los meses',
                  onAction: () async {
                    if (controller.selectedMonth.value != null) {
                      controller.selectMonth(null);
                    } else {
                      await Get.toNamed(AppRoutes.checkin);
                      controller.loadVisits();
                    }
                  },
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: controller.visits.length,
                itemBuilder: (context, index) {
                  final entry = controller.visits[index];
                  final place = entry.place;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: (place?.category.color ?? Colors.grey)
                            .withValues(alpha: 0.14),
                        child: Icon(
                          place?.category.icon ?? Icons.place_outlined,
                          color: place?.category.color ?? Colors.grey,
                        ),
                      ),
                      title: Text(
                        entry.placeName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Fecha: ${DateHelper.formatDateTime(entry.visit.visitedAt)}',
                            ),
                            if (place != null) ...[
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  CategoryBadge(category: place.category),
                                  if (!place.isActive)
                                    const StatusBadge(
                                      isActive: false,
                                      inactiveLabel: 'Lugar desactivado',
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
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
