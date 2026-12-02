import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../advisor/widgets/advisor_ui_components.dart';
import '../data/client_progress_demo_store.dart';
import '../models/client_progress_indicator.dart';
import '../widgets/progress_entry_dialog.dart';
import '../widgets/progress_trend_chart.dart';

class ProgressIndicatorDetailsScreen extends StatefulWidget {
  const ProgressIndicatorDetailsScreen({
    super.key,
    required this.indicator,
    required this.isAdvisor,
  });

  final ClientProgressIndicator indicator;
  final bool isAdvisor;

  @override
  State<ProgressIndicatorDetailsScreen> createState() =>
      _ProgressIndicatorDetailsScreenState();
}

class _ProgressIndicatorDetailsScreenState
    extends State<ProgressIndicatorDetailsScreen> {
  late ClientProgressIndicator _indicator = widget.indicator;
  int _periodDays = 30;

  bool get _canRegister => widget.isAdvisor
      ? _indicator.advisorCanUpdate
      : _indicator.clientCanUpdate;

  Future<void> _registerEntry() async {
    final entry = await showDialog<ProgressEntry>(
      context: context,
      builder: (_) => ProgressEntryDialog(
        indicator: _indicator,
        recordedBy: widget.isAdvisor ? 'Asesor' : 'Cliente',
      ),
    );
    if (entry == null || !mounted) return;
    setState(() => _indicator.addEntry(entry));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.isAdvisor
              ? 'Avance guardado.'
              : 'Avance guardado y compartido con tu asesor.',
        ),
      ),
    );
  }

  Future<void> _handleMenu(String action) async {
    if (action == 'pause') {
      setState(() => _indicator.isPaused = !_indicator.isPaused);
      return;
    }
    if (action == 'archive') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Archivar indicador'),
          content: const Text(
            'Se ocultará de los indicadores activos, pero conservará todo su historial.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Archivar'),
            ),
          ],
        ),
      );
      if (confirmed == true && mounted) {
        setState(() => _indicator.isArchived = true);
        Navigator.pop(context, true);
      }
      return;
    }
    if (action == 'edit') await _editIndicator();
  }

  Future<void> _editIndicator() async {
    final updated = await showDialog<ClientProgressIndicator>(
      context: context,
      builder: (_) => _EditIndicatorDialog(indicator: _indicator),
    );
    if (updated == null || !mounted) return;
    ClientProgressDemoStore.replaceIndicator(updated);
    setState(() => _indicator = updated);
  }

  @override
  Widget build(BuildContext context) {
    final canManage = widget.isAdvisor;
    return Scaffold(
      backgroundColor: widget.isAdvisor
          ? AdvisorColors.canvas
          : AppColors.homeBackground,
      appBar: AppBar(
        backgroundColor: widget.isAdvisor
            ? AdvisorColors.canvas
            : AppColors.homeBackground,
        foregroundColor: widget.isAdvisor
            ? AdvisorColors.ink
            : AppColors.textPrimary,
        elevation: 0,
        title: Text(
          _indicator.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          if (_canRegister && !_indicator.isPaused && !_indicator.isArchived)
            IconButton(
              tooltip: 'Registrar avance',
              onPressed: _registerEntry,
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
          if (canManage && !_indicator.isArchived)
            PopupMenuButton<String>(
              onSelected: _handleMenu,
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Editar indicador'),
                  ),
                ),
                PopupMenuItem(
                  value: 'pause',
                  child: ListTile(
                    dense: true,
                    leading: Icon(
                      _indicator.isPaused
                          ? Icons.play_circle_outline
                          : Icons.pause_circle_outline,
                    ),
                    title: Text(
                      _indicator.isPaused
                          ? 'Reanudar seguimiento'
                          : 'Pausar seguimiento',
                    ),
                  ),
                ),
                const PopupMenuItem(
                  value: 'archive',
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.archive_outlined),
                    title: Text('Archivar indicador'),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          if (_indicator.isPaused)
            _Notice(
              icon: Icons.pause_circle_outline,
              message: 'Seguimiento pausado. No se esperan nuevos registros.',
            ),
          Align(
            alignment: Alignment.centerRight,
            child: DropdownButton<int>(
              value: _periodDays,
              underline: const SizedBox.shrink(),
              items: const [7, 30, 90, 0]
                  .map(
                    (days) => DropdownMenuItem(
                      value: days,
                      child: Text(days == 0 ? 'Todo el historial' : '$days días'),
                    ),
                  )
                  .toList(),
              onChanged: (days) {
                if (days != null) setState(() => _periodDays = days);
              },
            ),
          ),
          const SizedBox(height: 12),
          if (_indicator.kind == ProgressIndicatorKind.milestone)
            _MilestoneChart(indicator: _indicator)
          else
            _ChartSurface(
              child: ProgressTrendChart(
                indicator: _indicator,
                height: 260,
                days: _periodDays == 0 ? null : _periodDays,
                lineColor: const Color(0xFFF2A385),
                textColor: const Color(0xFF74645E),
              ),
            ),
          const SizedBox(height: 22),
          Text(
            'Historial',
            style: TextStyle(
              color: widget.isAdvisor ? AdvisorColors.ink : AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          if (_visibleHistory.isEmpty)
            _Notice(
              icon: Icons.history_rounded,
              message: 'Todavía no hay registros para este indicador.',
            )
          else
            ..._visibleHistory.map(
              (entry) => _HistoryRow(
                indicator: _indicator,
                entry: entry,
                isAdvisor: widget.isAdvisor,
              ),
            ),
          if (!_canRegister && !widget.isAdvisor)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                'El asesor registra los avances de este indicador.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  List<ProgressEntry> get _visibleHistory {
    final threshold = _periodDays == 0
        ? null
        : DateTime.now().subtract(Duration(days: _periodDays));
    return _indicator.entries.reversed
        .where((entry) => threshold == null || !entry.recordedAt.isBefore(threshold))
        .toList();
  }
}

class _EditIndicatorDialog extends StatefulWidget {
  const _EditIndicatorDialog({required this.indicator});
  final ClientProgressIndicator indicator;

  @override
  State<_EditIndicatorDialog> createState() => _EditIndicatorDialogState();
}

class _EditIndicatorDialogState extends State<_EditIndicatorDialog> {
  late final _name = TextEditingController(text: widget.indicator.name);
  late final _unit = TextEditingController(text: widget.indicator.unit);
  late final _target = TextEditingController(
    text: widget.indicator.targetValue?.toString() ?? '',
  );
  late bool _clientCanUpdate = widget.indicator.clientCanUpdate;
  late bool _advisorCanUpdate = widget.indicator.advisorCanUpdate;

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _target.dispose();
    super.dispose();
  }

  void _save() {
    if (_name.text.trim().isEmpty || (!_clientCanUpdate && !_advisorCanUpdate)) {
      return;
    }
    final targetText = _target.text.trim();
    final target = targetText.isEmpty
        ? null
        : double.tryParse(targetText.replaceAll(',', '.'));
    if (targetText.isNotEmpty && target == null) return;
    Navigator.pop(
      context,
      widget.indicator.copyWith(
        name: _name.text.trim(),
        unit: _unit.text.trim(),
        targetValue: target,
        clearTarget: targetText.isEmpty,
        clientCanUpdate: _clientCanUpdate,
        advisorCanUpdate: _advisorCanUpdate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Editar indicador'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Nombre'),
          ),
          if (widget.indicator.kind == ProgressIndicatorKind.number)
            TextField(
              controller: _unit,
              decoration: const InputDecoration(labelText: 'Unidad'),
            ),
          if (widget.indicator.kind != ProgressIndicatorKind.milestone)
            TextField(
              controller: _target,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Meta (opcional)',
              ),
            ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _clientCanUpdate,
            title: const Text('Permitir registros del cliente'),
            onChanged: (value) =>
                setState(() => _clientCanUpdate = value ?? false),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _advisorCanUpdate,
            title: const Text('Permitir registros del asesor'),
            onChanged: (value) =>
                setState(() => _advisorCanUpdate = value ?? false),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _save, child: const Text('Guardar')),
    ],
  );
}

class _ChartSurface extends StatelessWidget {
  const _ChartSurface({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: .045), blurRadius: 12, offset: const Offset(0, 4)),
      ],
    ),
    child: child,
  );
}

class _MilestoneChart extends StatelessWidget {
  const _MilestoneChart({required this.indicator});
  final ClientProgressIndicator indicator;
  @override
  Widget build(BuildContext context) {
    final total = indicator.milestoneTotal ?? 0;
    return _ChartSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(indicator.currentDisplay, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          Row(
            children: List.generate(
              total,
              (index) => Expanded(
                child: Container(
                  height: 9,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: index < indicator.latestMilestones
                        ? const Color(0xFFF2A385)
                        : const Color(0xFFE9E2DE),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.message});
  final IconData icon;
  final String message;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(color: const Color(0xFFFFF1E9), borderRadius: BorderRadius.circular(12)),
    child: Row(children: [Icon(icon, size: 17, color: const Color(0xFF9B5B43)), const SizedBox(width: 8), Expanded(child: Text(message, style: const TextStyle(color: Color(0xFF69534A), fontSize: 12)))]),
  );
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.indicator, required this.entry, required this.isAdvisor});
  final ClientProgressIndicator indicator;
  final ProgressEntry entry;
  final bool isAdvisor;

  @override
  Widget build(BuildContext context) {
    final value = indicator.kind == ProgressIndicatorKind.milestone
        ? '${entry.completedMilestones ?? 0} de ${indicator.milestoneTotal} pasos'
        : indicator.formatValue(entry.value);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.calendar_month_outlined, size: 17, color: isAdvisor ? AdvisorColors.accent : AppColors.accentPink),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_date(entry.recordedAt)} · $value', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                if (entry.note.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(entry.note, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                ],
                if (isAdvisor)
                  Text('Registrado por ${entry.recordedBy.toLowerCase()}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _date(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')} ${_month(date.month)}';

String _month(int month) => const [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
][month - 1];
