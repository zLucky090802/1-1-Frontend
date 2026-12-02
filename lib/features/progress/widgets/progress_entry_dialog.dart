import 'package:flutter/material.dart';

import '../models/client_progress_indicator.dart';

class ProgressEntryDialog extends StatefulWidget {
  const ProgressEntryDialog({
    super.key,
    required this.indicator,
    required this.recordedBy,
  });

  final ClientProgressIndicator indicator;
  final String recordedBy;

  @override
  State<ProgressEntryDialog> createState() => _ProgressEntryDialogState();
}

class _ProgressEntryDialogState extends State<ProgressEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _valueController = TextEditingController();
  final _noteController = TextEditingController();
  double? _scaleValue;
  int? _milestones;
  DateTime _recordedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    final indicator = widget.indicator;
    if (indicator.kind == ProgressIndicatorKind.number) {
      _valueController.text = indicator.latestValue?.toString() ?? '';
    } else if (indicator.kind == ProgressIndicatorKind.scale) {
      _scaleValue = indicator.latestValue ?? 3;
    } else {
      _milestones = indicator.latestMilestones;
    }
  }

  @override
  void dispose() {
    _valueController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() {
    final indicator = widget.indicator;
    if (indicator.kind == ProgressIndicatorKind.number &&
        !_formKey.currentState!.validate()) {
      return;
    }
    Navigator.pop(
      context,
      ProgressEntry(
        recordedAt: _recordedAt,
        value: indicator.kind == ProgressIndicatorKind.number
            ? double.parse(_valueController.text.trim().replaceAll(',', '.'))
            : indicator.kind == ProgressIndicatorKind.scale
            ? _scaleValue
            : null,
        completedMilestones: indicator.kind == ProgressIndicatorKind.milestone
            ? _milestones
            : null,
        note: _noteController.text.trim(),
        recordedBy: widget.recordedBy,
      ),
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _recordedAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date != null && mounted) setState(() => _recordedAt = date);
  }

  @override
  Widget build(BuildContext context) {
    final indicator = widget.indicator;
    return AlertDialog(
      title: Text('Registrar avance · ${indicator.name}'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (indicator.kind == ProgressIndicatorKind.number)
                TextFormField(
                  controller: _valueController,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Valor actual',
                    suffixText: indicator.unit.isEmpty ? null : indicator.unit,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final parsed = double.tryParse(
                      (value ?? '').trim().replaceAll(',', '.'),
                    );
                    return parsed == null ? 'Ingresa un número válido.' : null;
                  },
                ),
              if (indicator.kind == ProgressIndicatorKind.scale) ...[
                const Text('¿Cómo valoras el avance?'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 5,
                  children: List.generate(5, (index) {
                    final value = (index + 1).toDouble();
                    return ChoiceChip(
                      label: Text('${index + 1}'),
                      selected: _scaleValue == value,
                      onSelected: (_) => setState(() => _scaleValue = value),
                    );
                  }),
                ),
              ],
              if (indicator.kind == ProgressIndicatorKind.milestone)
                DropdownButtonFormField<int>(
                  initialValue: _milestones,
                  decoration: InputDecoration(
                    labelText: 'Pasos completados',
                    border: const OutlineInputBorder(),
                  ),
                  items: List.generate(
                    (indicator.milestoneTotal ?? 0) + 1,
                    (index) => DropdownMenuItem(
                      value: index,
                      child: Text('$index de ${indicator.milestoneTotal}'),
                    ),
                  ),
                  onChanged: (value) => setState(() => _milestones = value),
                ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _selectDate,
                borderRadius: BorderRadius.circular(4),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha del registro',
                    prefixIcon: Icon(Icons.calendar_month_outlined),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(_dateLabel(_recordedAt)),
                ),
              ),
              const SizedBox(height: 13),
              TextField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Nota (opcional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Se guardará con la fecha seleccionada y tu nombre como responsable.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _save, child: const Text('Guardar avance')),
      ],
    );
  }
}

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
