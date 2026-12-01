import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/date_helper.dart';
import '../../routes/app_routes.dart';
import '../../widgets/empty_state_view.dart';
import 'checkin_controller.dart';

class CheckinView extends StatefulWidget {
  const CheckinView({super.key});

  @override
  State<CheckinView> createState() => _CheckinViewState();
}

class _CheckinViewState extends State<CheckinView> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit(CheckinController controller) async {
    final success = await controller.submitCheckin(_codeController.text);
    if (success) {
      _codeController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CheckinController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Visita')),
      body: Obx(() {
        if (controller.activePlaces.isEmpty) {
          return const EmptyStateView(
            icon: Icons.museum_outlined,
            title: 'No hay lugares activos',
            description: 'Actualmente no existen espacios culturales activos para registrar visitas.',
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.qr_code_2,
                                size: 32,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Sella tu pasaporte',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Text(
                                      'Elige el lugar y captura su código único de visita.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          DropdownButtonFormField<String>(
                            initialValue: controller.selectedPlaceId.value,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Espacio cultural',
                              prefixIcon: Icon(Icons.museum_outlined),
                            ),
                            items: controller.activePlaces
                                .map(
                                  (place) => DropdownMenuItem<String>(
                                    value: place.id,
                                    child: Text(
                                      '${place.name} (${place.municipality})',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: controller.selectPlace,
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _codeController,
                            textCapitalization: TextCapitalization.characters,
                            decoration: const InputDecoration(
                              labelText: 'Código de registro',
                              hintText: 'Ej. MUS-001, GAL-001, CEN-001',
                              prefixIcon: Icon(Icons.vpn_key_outlined),
                            ),
                            onSubmitted: (_) => _handleSubmit(controller),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 46,
                            child: FilledButton.icon(
                              onPressed: controller.isSubmitting.value
                                  ? null
                                  : () => _handleSubmit(controller),
                              icon: const Icon(Icons.verified_outlined),
                              label: const Text('Validar y registrar visita'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (controller.errorMessage.value != null) ...[
                    const SizedBox(height: 14),
                    Card(
                      color: Colors.red.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.red.shade700,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                controller.errorMessage.value!,
                                style: TextStyle(color: Colors.red.shade900),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (controller.lastRegisteredVisit.value != null) ...[
                    const SizedBox(height: 14),
                    Card(
                      color: Colors.green.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.green.shade700,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '¡Visita registrada con éxito!',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green.shade900,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Lugar: ${controller.lastVisitedPlace.value?.name ?? ''}',
                            ),
                            Text(
                              'Fecha y hora: ${DateHelper.formatDateTime(controller.lastRegisteredVisit.value!.visitedAt)}',
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      Get.toNamed(AppRoutes.passport),
                                  icon: const Icon(Icons.book_outlined),
                                  label: const Text('Ver pasaporte'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      Get.toNamed(AppRoutes.challenges),
                                  icon: const Icon(Icons.emoji_events_outlined),
                                  label: const Text('Ver retos'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
