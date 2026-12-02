import 'package:flutter/material.dart';

import '../../progress/data/client_progress_demo_store.dart';
import '../../progress/models/client_progress_indicator.dart';
import '../../progress/widgets/progress_entry_dialog.dart';
import '../models/advisor_client.dart';
import '../widgets/advisor_ui_components.dart';

class AdvisorClientProgressScreen extends StatefulWidget {
  const AdvisorClientProgressScreen({super.key, required this.client});

  final AdvisorClient client;

  @override
  State<AdvisorClientProgressScreen> createState() =>
      _AdvisorClientProgressScreenState();
}

class _AdvisorClientProgressScreenState
    extends State<AdvisorClientProgressScreen> {
  List<ClientProgressIndicator> get _indicators =>
      ClientProgressDemoStore.forClient(widget.client.id);

  Future<void> _createIndicator() async {
    final indicator = await showModalBottomSheet<ClientProgressIndicator>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AdvisorColors.canvas,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AdvisorProgressIndicatorEditor(clientId: widget.client.id),
    );
    if (indicator == null || !mounted) return;
    setState(() => ClientProgressDemoStore.addIndicator(indicator));
  }

  Future<void> _openIndicator(ClientProgressIndicator indicator) async {
    final shouldUpdate = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AdvisorColors.canvas,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                indicator.name,
                style: const TextStyle(
                  color: AdvisorColors.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${indicator.kind.label} · ${indicator.frequency}',
                style: const TextStyle(color: AdvisorColors.secondary),
              ),
              const SizedBox(height: 14),
              AdvisorSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Inicial: ${indicator.initialDisplay}'),
                    const SizedBox(height: 4),
                    Text('Actual: ${indicator.currentDisplay}'),
                    if (indicator.targetValue != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Meta: ${indicator.formatValue(indicator.targetValue)}',
                      ),
                    ],
                    const SizedBox(height: 9),
                    LinearProgressIndicator(
                      value: indicator.normalizedProgress,
                      color: AdvisorColors.accent,
                      backgroundColor: AdvisorColors.accentSoft,
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Historial',
                style: TextStyle(
                  color: AdvisorColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              if (indicator.entries.isEmpty)
                const Text(
                  'Todavía no hay registros.',
                  style: TextStyle(color: AdvisorColors.secondary),
                )
              else
                ...indicator.entries.reversed.take(5).map(
                  (entry) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.history_rounded,
                      color: AdvisorColors.accent,
                    ),
                    title: Text(_entryValue(indicator, entry)),
                    subtitle: Text(
                      '${_dateLabel(entry.recordedAt)} · ${entry.recordedBy}${entry.note.isEmpty ? '' : ' · ${entry.note}'}',
                    ),
                  ),
                ),
              if (indicator.advisorCanUpdate) ...[
                const SizedBox(height: 9),
                AdvisorPrimaryButton(
                  label: 'Registrar avance',
                  onPressed: () => Navigator.pop(context, true),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (shouldUpdate != true || !mounted) return;
    final entry = await showDialog<ProgressEntry>(
      context: context,
      builder: (_) => ProgressEntryDialog(
        indicator: indicator,
        recordedBy: 'Asesor',
      ),
    );
    if (entry == null || !mounted) return;
    setState(() => indicator.addEntry(entry));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AdvisorColors.canvas,
    body: SafeArea(
      child: Column(
        children: [
          _ProgressHeader(onBack: () => Navigator.maybePop(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
              children: [
                Row(
                  children: [
                    AdvisorAvatar(name: widget.client.name, radius: 25),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.client.name,
                            style: const TextStyle(
                              color: AdvisorColors.ink,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            widget.client.profession,
                            style: const TextStyle(
                              color: AdvisorColors.secondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Indicadores de progreso',
                  style: TextStyle(
                    color: AdvisorColors.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Seguimiento personalizado para este cliente.',
                  style: TextStyle(
                    color: AdvisorColors.secondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                if (_indicators.isEmpty)
                  AdvisorSurfaceCard(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.insights_outlined,
                          color: AdvisorColors.accent,
                          size: 32,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Aún no hay indicadores para este cliente.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AdvisorColors.secondary),
                        ),
                        TextButton.icon(
                          onPressed: _createIndicator,
                          icon: const Icon(Icons.add),
                          label: const Text('Crear primer indicador'),
                        ),
                      ],
                    ),
                  )
                else
                  ..._indicators.map(
                    (indicator) => _IndicatorCard(
                      indicator: indicator,
                      onTap: () => _openIndicator(indicator),
                    ),
                  ),
                if (_indicators.isNotEmpty)
                  AdvisorPrimaryButton(
                    label: 'Agregar indicador',
                    onPressed: _createIndicator,
                  ),
                const SizedBox(height: 12),
                const _PrivacyHint(),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class AdvisorProgressIndicatorEditor extends StatefulWidget {
  const AdvisorProgressIndicatorEditor({super.key, required this.clientId});
  final String clientId;

  @override
  State<AdvisorProgressIndicatorEditor> createState() =>
      _AdvisorProgressIndicatorEditorState();
}

class _AdvisorProgressIndicatorEditorState
    extends State<AdvisorProgressIndicatorEditor> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _unit = TextEditingController();
  final _initial = TextEditingController();
  final _target = TextEditingController();
  final _description = TextEditingController();
  final _milestones = TextEditingController(text: '5');
  ProgressIndicatorKind _kind = ProgressIndicatorKind.number;
  String _frequency = 'Semanal';
  bool _clientCanUpdate = true;
  bool _advisorCanUpdate = true;

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _initial.dispose();
    _target.dispose();
    _description.dispose();
    _milestones.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (!_clientCanUpdate && !_advisorCanUpdate) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Elige al menos una persona responsable.')),
      );
      return;
    }
    final indicator = ClientProgressIndicator(
      id: '${widget.clientId}_${DateTime.now().microsecondsSinceEpoch}',
      clientId: widget.clientId,
      name: _name.text.trim(),
      kind: _kind,
      unit: _kind == ProgressIndicatorKind.number ? _unit.text.trim() : '',
      initialValue: _kind == ProgressIndicatorKind.milestone
          ? null
          : double.tryParse(_initial.text.trim().replaceAll(',', '.')),
      targetValue: _kind == ProgressIndicatorKind.milestone
          ? null
          : double.tryParse(_target.text.trim().replaceAll(',', '.')),
      milestoneTotal: _kind == ProgressIndicatorKind.milestone
          ? int.tryParse(_milestones.text.trim())
          : null,
      clientCanUpdate: _clientCanUpdate,
      advisorCanUpdate: _advisorCanUpdate,
      frequency: _frequency,
      description: _description.text.trim(),
    );
    Navigator.pop(context, indicator);
  }

  String? _validateOptionalNumber(String? value) {
    if ((value ?? '').trim().isEmpty) return null;
    return double.tryParse(value!.trim().replaceAll(',', '.')) == null
        ? 'Ingresa un número válido.'
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final availableHeight = (media.size.height - media.viewInsets.bottom) * .9;
    return SizedBox(
      height: availableHeight,
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
          children: [
            const Text(
              'Nuevo indicador',
              style: TextStyle(
                color: AdvisorColors.ink,
                fontSize: 21,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                hintText: 'Ej. Consultas recibidas',
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? 'Escribe un nombre para el indicador.'
                  : null,
            ),
            const SizedBox(height: 14),
            const Text('Tipo de indicador'),
            const SizedBox(height: 7),
            Wrap(
              spacing: 7,
              children: ProgressIndicatorKind.values
                  .map(
                    (kind) => ChoiceChip(
                      label: Text(kind.label),
                      selected: _kind == kind,
                      onSelected: (_) => setState(() => _kind = kind),
                    ),
                  )
                  .toList(),
            ),
            if (_kind == ProgressIndicatorKind.number) ...[
              const SizedBox(height: 10),
              TextFormField(
                controller: _unit,
                decoration: const InputDecoration(
                  labelText: 'Unidad',
                  hintText: 'kg, consultas/mes, horas…',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            if (_kind == ProgressIndicatorKind.milestone) ...[
              const SizedBox(height: 10),
              TextFormField(
                controller: _milestones,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Cantidad total de pasos',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    (int.tryParse((value ?? '').trim()) ?? 0) < 1
                    ? 'Ingresa al menos un paso.'
                    : null,
              ),
            ],
            if (_kind != ProgressIndicatorKind.milestone) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _initial,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Valor inicial',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          (double.tryParse((value ?? '').trim().replaceAll(',', '.')) == null)
                          ? 'Requerido'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: TextFormField(
                      controller: _target,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Meta (opcional)',
                        border: OutlineInputBorder(),
                      ),
                      validator: _validateOptionalNumber,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            const Text('Quién puede registrar avances'),
            CheckboxListTile(
              value: _clientCanUpdate,
              contentPadding: EdgeInsets.zero,
              title: const Text('Cliente'),
              subtitle: const Text('Puede registrar sus propios avances.'),
              onChanged: (value) =>
                  setState(() => _clientCanUpdate = value ?? false),
            ),
            CheckboxListTile(
              value: _advisorCanUpdate,
              contentPadding: EdgeInsets.zero,
              title: const Text('Asesor'),
              subtitle: const Text('También puede registrar avances.'),
              onChanged: (value) =>
                  setState(() => _advisorCanUpdate = value ?? false),
            ),
            DropdownButtonFormField<String>(
              initialValue: _frequency,
              decoration: const InputDecoration(
                labelText: 'Frecuencia sugerida',
                border: OutlineInputBorder(),
              ),
              items: const [
                'Diaria',
                'Semanal',
                'Mensual',
                'Después de cada sesión',
                'Al completar cada paso',
              ].map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _frequency = value);
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _description,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            AdvisorPrimaryButton(label: 'Guardar indicador', onPressed: _save),
          ],
        ),
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.onBack});
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 54,
    child: Row(
      children: [
        IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18)),
        const Expanded(
          child: Text(
            'Progreso del cliente',
            textAlign: TextAlign.center,
            style: TextStyle(color: AdvisorColors.ink, fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 48),
      ],
    ),
  );
}

class _IndicatorCard extends StatelessWidget {
  const _IndicatorCard({required this.indicator, required this.onTap});
  final ClientProgressIndicator indicator;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: AdvisorSurfaceCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(indicator.name, style: const TextStyle(color: AdvisorColors.ink, fontSize: 15, fontWeight: FontWeight.w700))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(color: AdvisorColors.accentSoft, borderRadius: BorderRadius.circular(14)),
                child: Text(indicator.kind.label, style: const TextStyle(color: AdvisorColors.accent, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(indicator.currentDisplay, style: const TextStyle(color: AdvisorColors.ink, fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            '${indicator.kind == ProgressIndicatorKind.milestone ? 'Progreso' : 'Inicial: ${indicator.initialDisplay}'}${indicator.targetValue == null ? '' : ' · Meta: ${indicator.formatValue(indicator.targetValue)}'}',
            style: const TextStyle(color: AdvisorColors.secondary, fontSize: 11),
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(value: indicator.normalizedProgress, color: AdvisorColors.accent, backgroundColor: AdvisorColors.accentSoft, minHeight: 6, borderRadius: BorderRadius.circular(8)),
          const SizedBox(height: 7),
          Text(
            indicator.latestEntry == null
                ? 'Sin registros todavía'
                : 'Actualizado por ${indicator.latestEntry!.recordedBy.toLowerCase()} · ${_dateLabel(indicator.latestEntry!.recordedAt)}',
            style: const TextStyle(color: AdvisorColors.secondary, fontSize: 10),
          ),
        ],
      ),
    ),
  );
}

class _PrivacyHint extends StatelessWidget {
  const _PrivacyHint();
  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Icon(Icons.lock_outline, size: 15, color: AdvisorColors.secondary),
      SizedBox(width: 6),
      Expanded(
        child: Text(
          'Los indicadores solo son visibles para este cliente y su asesor.',
          style: TextStyle(color: AdvisorColors.secondary, fontSize: 11),
        ),
      ),
    ],
  );
}

String _entryValue(ClientProgressIndicator indicator, ProgressEntry entry) =>
    indicator.kind == ProgressIndicatorKind.milestone
    ? '${entry.completedMilestones ?? 0} de ${indicator.milestoneTotal} pasos'
    : indicator.formatValue(entry.value);

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
