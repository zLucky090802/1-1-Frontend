import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../models/advisor_follow_up_task.dart';
import '../widgets/advisor_ui_components.dart';

class AdvisorTaskEditorScreen extends StatefulWidget {
  const AdvisorTaskEditorScreen({
    super.key,
    this.task,
    this.clientName = 'María Ríos',
  });

  final AdvisorFollowUpTask? task;
  final String clientName;

  @override
  State<AdvisorTaskEditorScreen> createState() =>
      _AdvisorTaskEditorScreenState();
}

class _AdvisorTaskEditorScreenState extends State<AdvisorTaskEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final List<TextEditingController> _stepControllers;
  late DateTime _dueDate;
  late AdvisorTaskStatus _status;
  late List<AdvisorTaskResource> _resources;
  String? _resourceError;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController = TextEditingController(
      text: task?.description ?? '',
    );
    _stepControllers = (task?.steps ?? <String>[])
        .map((step) => TextEditingController(text: step))
        .toList();
    _dueDate = task?.dueDate ?? DateTime(2026, 12, 18);
    _status = task?.status ?? AdvisorTaskStatus.draft;
    _resources = List.of(task?.resources ?? const []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    for (final controller in _stepControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2035),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: AdvisorColors.accent,
            surface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _pickResource(AdvisorResourceKind kind) async {
    setState(() => _resourceError = null);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: kind == AdvisorResourceKind.video
            ? ['mp4', 'mov', 'm4v']
            : ['pdf', 'doc', 'docx', 'txt', 'png', 'jpg', 'jpeg'],
      );
      if (result == null || !mounted) return;
      final fileName = result.files.single.name;
      setState(() {
        _resources.add(
          AdvisorTaskResource(
            name: kind == AdvisorResourceKind.video
                ? 'Video · ${fileName.split('.').first}'
                : fileName,
            kind: kind,
          ),
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(
        () =>
            _resourceError = 'No se pudo cargar el recurso. Intenta de nuevo.',
      );
    }
  }

  void _addStep() =>
      setState(() => _stepControllers.add(TextEditingController()));

  void _removeStep(int index) {
    final controller = _stepControllers.removeAt(index);
    controller.dispose();
    setState(() {});
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final task = AdvisorFollowUpTask(
      id: widget.task?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      steps: _stepControllers
          .map((controller) => controller.text.trim())
          .where((step) => step.isNotEmpty)
          .toList(),
      dueDate: _dueDate,
      status: _status,
      resources: List.of(_resources),
      completedSteps: widget.task?.completedSteps ?? 0,
    );
    Navigator.pop(context, task);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdvisorColors.canvas,
      appBar: AppBar(
        backgroundColor: AdvisorColors.canvas,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
        ),
        title: Text(_isEditing ? 'Editar tarea' : 'Nueva tarea'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AdvisorColors.accentSoft.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  AdvisorAvatar(name: widget.clientName, radius: 24),
                  SizedBox(width: 11),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.clientName,
                        style: TextStyle(
                          color: AdvisorColors.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Asignada a este cliente',
                        style: TextStyle(
                          color: AdvisorColors.secondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _FieldLabel(label: 'Título', required: true),
            const SizedBox(height: 7),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: _inputDecoration(
                'Ej. Registrar hábitos de la semana',
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Escribe un título para la tarea.'
                  : null,
            ),
            const SizedBox(height: 16),
            const _FieldLabel(label: 'Descripción'),
            const SizedBox(height: 7),
            TextFormField(
              controller: _descriptionController,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: _inputDecoration('Explica qué debe hacer el cliente'),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(child: _FieldLabel(label: 'Pasos')),
                TextButton.icon(
                  onPressed: _addStep,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Añadir paso'),
                  style: TextButton.styleFrom(
                    foregroundColor: AdvisorColors.accent,
                  ),
                ),
              ],
            ),
            if (_stepControllers.isEmpty)
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  border: Border.all(color: AdvisorColors.border),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Text(
                  'Agrega pasos si quieres que el cliente pueda reportar su progreso.',
                  style: TextStyle(
                    color: AdvisorColors.secondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ..._stepControllers.asMap().entries.map((entry) {
              final index = entry.key;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.drag_indicator,
                      color: AdvisorColors.secondary,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: TextFormField(
                        controller: entry.value,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: _inputDecoration('Paso ${index + 1}'),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _removeStep(index),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AdvisorColors.accent,
                      ),
                      tooltip: 'Quitar paso',
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 10),
            const _FieldLabel(label: 'Fecha de vencimiento'),
            const SizedBox(height: 7),
            _PickerField(
              icon: Icons.calendar_today_outlined,
              label: _dateLabel(_dueDate),
              onTap: _pickDueDate,
            ),
            const SizedBox(height: 18),
            const _FieldLabel(label: 'Recursos'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _OutlinedAction(
                    icon: Icons.attach_file_rounded,
                    label: 'Añadir archivo',
                    onTap: () => _pickResource(AdvisorResourceKind.file),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _OutlinedAction(
                    icon: Icons.play_circle_outline,
                    label: 'Añadir video',
                    onTap: () => _pickResource(AdvisorResourceKind.video),
                  ),
                ),
              ],
            ),
            if (_resources.isNotEmpty) ...[
              const SizedBox(height: 9),
              ..._resources.asMap().entries.map((entry) {
                final index = entry.key;
                final resource = entry.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AdvisorColors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        resource.kind == AdvisorResourceKind.video
                            ? Icons.play_circle_outline
                            : Icons.description_outlined,
                        color: AdvisorColors.accent,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          resource.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AdvisorColors.ink,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            setState(() => _resources.removeAt(index)),
                        constraints: const BoxConstraints.tightFor(
                          width: 32,
                          height: 32,
                        ),
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.close, size: 17),
                      ),
                    ],
                  ),
                );
              }),
            ],
            if (_resourceError != null) ...[
              const SizedBox(height: 9),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEFEC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE8B1A3)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AdvisorColors.accent,
                      size: 18,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        _resourceError!,
                        style: const TextStyle(
                          color: AdvisorColors.ink,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _pickResource(AdvisorResourceKind.file),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            const _FieldLabel(label: 'Guardar como'),
            const SizedBox(height: 8),
            SegmentedButton<AdvisorTaskStatus>(
              segments: const [
                ButtonSegment(
                  value: AdvisorTaskStatus.draft,
                  label: Text('Borrador'),
                ),
                ButtonSegment(
                  value: AdvisorTaskStatus.active,
                  label: Text('Activa'),
                ),
              ],
              selected: {
                _status == AdvisorTaskStatus.completed
                    ? AdvisorTaskStatus.active
                    : _status,
              },
              onSelectionChanged: (selection) =>
                  setState(() => _status = selection.first),
              style: SegmentedButton.styleFrom(
                foregroundColor: AdvisorColors.ink,
                selectedForegroundColor: AdvisorColors.accent,
                selectedBackgroundColor: AdvisorColors.accentSoft,
                side: const BorderSide(color: AdvisorColors.border),
              ),
            ),
            const SizedBox(height: 20),
            AdvisorPrimaryButton(
              label: _isEditing ? 'Guardar cambios' : 'Guardar tarea',
              onPressed: _save,
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: label,
      style: const TextStyle(
        color: AdvisorColors.ink,
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
      children: [
        if (required)
          const TextSpan(
            text: ' *',
            style: TextStyle(color: AdvisorColors.accent),
          ),
      ],
    ),
  );
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(13),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AdvisorColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AdvisorColors.secondary, size: 18),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(color: AdvisorColors.ink, fontSize: 13),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: AdvisorColors.secondary),
          ],
        ),
      ),
    ),
  );
}

class _OutlinedAction extends StatelessWidget {
  const _OutlinedAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    icon: Icon(icon, size: 17),
    label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    style: OutlinedButton.styleFrom(
      foregroundColor: AdvisorColors.accent,
      side: const BorderSide(color: AdvisorColors.accent),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

InputDecoration _inputDecoration(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: const TextStyle(color: AdvisorColors.secondary, fontSize: 13),
  filled: true,
  fillColor: Colors.white,
  contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: AdvisorColors.border),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: AdvisorColors.border),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: AdvisorColors.accent, width: 1.4),
  ),
);

String _dateLabel(DateTime date) =>
    '${date.day} ${_monthName(date.month)} ${date.year}';

String _monthName(int month) => const [
  '',
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
][month];
