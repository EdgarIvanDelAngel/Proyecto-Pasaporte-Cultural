import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/app_errors.dart';
import '../../core/cultural_category.dart';
import '../../core/date_helper.dart';
import '../../data/models/challenge_model.dart';
import '../../data/models/place_model.dart';
import '../../data/services/challenge_service.dart';
import '../../data/services/place_service.dart';
import '../../widgets/cultural_badge.dart';
import '../../widgets/empty_state_view.dart';
import 'admin_controller.dart';

class AdminView extends StatelessWidget {
  const AdminView({super.key});

  Future<void> _openPlaceForm(
    BuildContext context,
    AdminController controller, {
    PlaceModel? existing,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          _PlaceFormDialog(controller: controller, existing: existing),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Lugar cultural creado correctamente.'
                : 'Lugar cultural actualizado correctamente.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDeactivatePlace(
    BuildContext context,
    AdminController controller,
    PlaceModel place,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Desactivar espacio cultural'),
        content: Text(
          '¿Deseas desactivar "${place.name}"?\n\n'
          'Dejará de aparecer en el catálogo y no aceptará nuevas visitas, pero se conservarán todas las visitas ya registradas en los pasaportes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Desactivar'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;
    try {
      await controller.deactivatePlace(place.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${place.name}" ha sido desactivado.')),
        );
      }
    } on AppException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  Future<void> _openChallengeForm(
    BuildContext context,
    AdminController controller, {
    ChallengeModel? existing,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          _ChallengeFormDialog(controller: controller, existing: existing),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Reto cultural creado correctamente.'
                : 'Reto cultural actualizado correctamente.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Administración (Editor)'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.museum_outlined), text: 'Lugares'),
              Tab(icon: Icon(Icons.emoji_events_outlined), text: 'Retos'),
            ],
          ),
        ),
        body: Obx(() {
          if (controller.accessError.value != null) {
            return EmptyStateView(
              icon: Icons.block,
              title: 'Acceso restringido',
              description: controller.accessError.value!,
            );
          }

          return TabBarView(
            children: [
              // --- TAB LUGARES ---
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Espacios registrados (${controller.allPlaces.length})',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        FilledButton.icon(
                          onPressed: () => _openPlaceForm(context, controller),
                          icon: const Icon(Icons.add),
                          label: const Text('Nuevo lugar'),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: controller.allPlaces.isEmpty
                        ? const EmptyStateView(
                            icon: Icons.museum_outlined,
                            title: 'Sin lugares registrados',
                            description: 'Crea el primer espacio cultural.',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(14),
                            itemCount: controller.allPlaces.length,
                            itemBuilder: (context, index) {
                              final place = controller.allPlaces[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  title: Text(
                                    place.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        CategoryBadge(category: place.category),
                                        StatusBadge(isActive: place.isActive),
                                        Chip(
                                          label: Text(
                                            'Código: ${place.registrationCode}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                            ),
                                          ),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ],
                                    ),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'Editar lugar',
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () => _openPlaceForm(
                                          context,
                                          controller,
                                          existing: place,
                                        ),
                                      ),
                                      if (place.isActive)
                                        IconButton(
                                          tooltip: 'Desactivar lugar',
                                          icon: Icon(
                                            Icons.visibility_off_outlined,
                                            color: Colors.red.shade700,
                                          ),
                                          onPressed: () =>
                                              _confirmDeactivatePlace(
                                                context,
                                                controller,
                                                place,
                                              ),
                                        )
                                      else
                                        IconButton(
                                          tooltip: 'Reactivar lugar',
                                          icon: Icon(
                                            Icons.visibility_outlined,
                                            color: Colors.green.shade700,
                                          ),
                                          onPressed: () => controller
                                              .activatePlace(place.id),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),

              // --- TAB RETOS ---
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Retos registrados (${controller.allChallenges.length})',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        FilledButton.icon(
                          onPressed: () =>
                              _openChallengeForm(context, controller),
                          icon: const Icon(Icons.add),
                          label: const Text('Nuevo reto'),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: controller.allChallenges.isEmpty
                        ? const EmptyStateView(
                            icon: Icons.emoji_events_outlined,
                            title: 'Sin retos registrados',
                            description: 'Crea el primer reto cultural.',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(14),
                            itemCount: controller.allChallenges.length,
                            itemBuilder: (context, index) {
                              final challenge = controller.allChallenges[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  title: Text(
                                    challenge.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        CategoryBadge(
                                          category: challenge.category,
                                        ),
                                        StatusBadge(
                                          isActive: challenge.isActive,
                                        ),
                                        Text(
                                          'Meta: ${challenge.goal} · '
                                          '${DateHelper.formatDate(challenge.startDate)} – '
                                          '${DateHelper.formatDate(challenge.endDate)}',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  trailing: IconButton(
                                    tooltip: 'Editar reto',
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () => _openChallengeForm(
                                      context,
                                      controller,
                                      existing: challenge,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}

/// Formulario modal para crear o editar un lugar cultural conservando la captura ante errores (Regla 10).
class _PlaceFormDialog extends StatefulWidget {
  final AdminController controller;
  final PlaceModel? existing;

  const _PlaceFormDialog({required this.controller, this.existing});

  @override
  State<_PlaceFormDialog> createState() => _PlaceFormDialogState();
}

class _PlaceFormDialogState extends State<_PlaceFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _municipalityController;
  late final TextEditingController _addressController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _scheduleController;
  late final TextEditingController _codeController;
  late CulturalCategory _category;
  late bool _isActive;

  Map<String, String> _fieldErrors = <String, String>{};
  String? _generalError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _nameController = TextEditingController(text: p?.name ?? '');
    _municipalityController = TextEditingController(
      text: p?.municipality ?? '',
    );
    _addressController = TextEditingController(text: p?.address ?? '');
    _descriptionController = TextEditingController(text: p?.description ?? '');
    _scheduleController = TextEditingController(text: p?.schedule ?? '');
    _codeController = TextEditingController(text: p?.registrationCode ?? '');
    _category = p?.category ?? CulturalCategory.museo;
    _isActive = p?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _municipalityController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    _scheduleController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _fieldErrors = <String, String>{};
      _generalError = null;
    });

    try {
      await widget.controller.savePlace(
        PlaceInput(
          id: widget.existing?.id,
          name: _nameController.text,
          category: _category,
          municipality: _municipalityController.text,
          address: _addressController.text,
          description: _descriptionController.text,
          schedule: _scheduleController.text,
          registrationCode: _codeController.text,
          isActive: _isActive,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ValidationException catch (error) {
      setState(() {
        _saving = false;
        _generalError = error.message;
        _fieldErrors = error.fieldErrors;
      });
    } on AppException catch (error) {
      setState(() {
        _saving = false;
        _generalError = error.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Nuevo lugar' : 'Editar lugar'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_generalError != null) ...[
                Text(
                  _generalError!,
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nombre del lugar',
                  errorText: _fieldErrors['name'],
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<CulturalCategory>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: CulturalCategory.values
                    .map(
                      (c) => DropdownMenuItem(value: c, child: Text(c.label)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _municipalityController,
                decoration: InputDecoration(
                  labelText: 'Municipio',
                  errorText: _fieldErrors['municipality'],
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: 'Dirección',
                  errorText: _fieldErrors['address'],
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _scheduleController,
                decoration: InputDecoration(
                  labelText: 'Horario',
                  errorText: _fieldErrors['schedule'],
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _codeController,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: 'Código único de registro',
                  hintText: 'Ej. MUS-005',
                  errorText: _fieldErrors['registrationCode'],
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Descripción',
                  errorText: _fieldErrors['description'],
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Lugar activo en catálogo'),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

/// Formulario modal para crear o editar un reto cultural conservando captura ante errores (Regla 5 y 10).
class _ChallengeFormDialog extends StatefulWidget {
  final AdminController controller;
  final ChallengeModel? existing;

  const _ChallengeFormDialog({required this.controller, this.existing});

  @override
  State<_ChallengeFormDialog> createState() => _ChallengeFormDialogState();
}

class _ChallengeFormDialogState extends State<_ChallengeFormDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _goalController;
  late CulturalCategory _category;
  late DateTime _startDate;
  late DateTime _endDate;
  late bool _isActive;

  Map<String, String> _fieldErrors = <String, String>{};
  String? _generalError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    final now = DateHelper.normalizeLocalDate(DateTime.now());
    _titleController = TextEditingController(text: c?.title ?? '');
    _descriptionController = TextEditingController(text: c?.description ?? '');
    _goalController = TextEditingController(text: (c?.goal ?? 2).toString());
    _category = c?.category ?? CulturalCategory.museo;
    _startDate = c?.startDate ?? DateTime(now.year, now.month, 1);
    _endDate = c?.endDate ?? DateTime(now.year, 12, 31);
    _isActive = c?.isActive ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _fieldErrors = <String, String>{};
      _generalError = null;
    });

    final parsedGoal = int.tryParse(_goalController.text.trim()) ?? 0;

    try {
      await widget.controller.saveChallenge(
        ChallengeInput(
          id: widget.existing?.id,
          title: _titleController.text,
          description: _descriptionController.text,
          category: _category,
          goal: parsedGoal,
          startDate: _startDate,
          endDate: _endDate,
          isActive: _isActive,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ValidationException catch (error) {
      setState(() {
        _saving = false;
        _generalError = error.message;
        _fieldErrors = error.fieldErrors;
      });
    } on AppException catch (error) {
      setState(() {
        _saving = false;
        _generalError = error.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Nuevo reto' : 'Editar reto'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_generalError != null) ...[
                Text(
                  _generalError!,
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Título del reto',
                  errorText: _fieldErrors['title'],
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Descripción',
                  errorText: _fieldErrors['description'],
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<CulturalCategory>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: CulturalCategory.values
                    .map(
                      (c) => DropdownMenuItem(value: c, child: Text(c.label)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _goalController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Meta (entero mayor a 0)',
                  errorText: _fieldErrors['goal'],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickDate(isStart: true),
                      child: Text(
                        'Inicio: ${DateHelper.formatDate(_startDate)}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickDate(isStart: false),
                      child: Text('Fin: ${DateHelper.formatDate(_endDate)}'),
                    ),
                  ),
                ],
              ),
              if (_fieldErrors['dateRange'] != null) ...[
                const SizedBox(height: 6),
                Text(
                  _fieldErrors['dateRange']!,
                  style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                ),
              ],
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Reto activo'),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
