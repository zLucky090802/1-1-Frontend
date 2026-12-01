import 'package:flutter/material.dart';

import '../../progress/data/client_progress_demo_store.dart';
import '../../progress/models/client_progress_indicator.dart';
import '../../progress/screens/progress_indicator_details_screen.dart';
import '../../progress/widgets/progress_trend_chart.dart';
import '../models/advisor_client.dart';
import '../widgets/advisor_ui_components.dart';
import 'advisor_client_progress_screen.dart';
import 'advisor_plan_tasks_screen.dart';

class AdvisorClientProgressDashboardScreen extends StatefulWidget {
  const AdvisorClientProgressDashboardScreen({
    super.key,
    required this.client,
  });

  final AdvisorClient client;

  @override
  State<AdvisorClientProgressDashboardScreen> createState() =>
      _AdvisorClientProgressDashboardScreenState();
}

class _AdvisorClientProgressDashboardScreenState
    extends State<AdvisorClientProgressDashboardScreen> {
  final ScrollController _scrollController = ScrollController();
  int _tabIndex = 0;
  int _periodDays = 30;
  ProgressIndicatorKind? _kindFilter;
  String _statusFilter = 'tracking';
  String? _trendIndicatorId;

  List<ClientProgressIndicator> get _allIndicators =>
      ClientProgressDemoStore.forClient(widget.client.id);

  List<ClientProgressIndicator> get _activeIndicators =>
      _allIndicators.where((item) => !item.isArchived).toList();

  List<ClientProgressIndicator> get _trendIndicators => _activeIndicators
      .where((item) => item.kind != ProgressIndicatorKind.milestone)
      .toList();

  int get _trackingCount => _activeIndicators
      .where((item) => !item.isPaused && !item.goalReached)
      .length;

  List<ClientProgressIndicator> get _visibleIndicators =>
      _allIndicators.where((item) {
        if (_statusFilter == 'archived') {
          if (!item.isArchived) return false;
        } else if (item.isArchived) {
          return false;
        }
        if (_kindFilter != null && item.kind != _kindFilter) return false;
        if (_statusFilter == 'tracking' &&
            (item.isPaused || item.goalReached)) {
          return false;
        }
        if (_statusFilter == 'goal' && !item.goalReached) return false;
        if (_statusFilter == 'paused' && !item.isPaused) return false;
        if (_periodDays > 0 && item.latestEntry != null) {
          if (DateTime.now().difference(item.latestEntry!.recordedAt).inDays >
              _periodDays) {
            return false;
          }
        }
        return true;
      }).toList();

  Future<void> _createIndicator() async {
    final indicator = await showModalBottomSheet<ClientProgressIndicator>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AdvisorColors.canvas,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AdvisorProgressIndicatorEditor(
        clientId: widget.client.id,
      ),
    );
    if (indicator == null || !mounted) return;
    setState(() => ClientProgressDemoStore.addIndicator(indicator));
  }

  Future<void> _openIndicator(ClientProgressIndicator indicator) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ProgressIndicatorDetailsScreen(
          indicator: indicator,
          isAdvisor: true,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _showFilters() async {
    final filters = await showModalBottomSheet<_IndicatorFilter>(
      context: context,
      backgroundColor: AdvisorColors.canvas,
      showDragHandle: true,
      builder: (_) => _IndicatorFilterSheet(
        initialKind: _kindFilter,
        initialStatus: _statusFilter,
      ),
    );
    if (filters == null || !mounted) return;
    setState(() {
      _kindFilter = filters.kind;
      _statusFilter = filters.status;
    });
  }

  void _openTasks() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdvisorPlanTasksScreen(
          clientName: widget.client.name,
          planTitle: widget.client.planTitle,
          completedTaskCount: widget.client.completedTasks,
          totalTaskCount: widget.client.totalTasks,
        ),
      ),
    );
  }

  void _selectTab(int index) {
    setState(() => _tabIndex = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AdvisorColors.canvas,
    body: SafeArea(
      child: Column(
        children: [
          _DashboardHeader(
            title: 'Progreso · ${widget.client.name}',
            onBack: () => Navigator.maybePop(context),
            onAdd: _tabIndex == 2 ? null : _createIndicator,
          ),
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
              children: [
                Row(
                  children: [
                    AdvisorAvatar(name: widget.client.name, radius: 23),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.client.profession,
                        style: const TextStyle(
                          color: AdvisorColors.secondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_tabIndex != 2) ...[
                  const SizedBox(height: 12),
                  _PeriodSelector(
                    days: _periodDays,
                    onChanged: (days) => setState(() => _periodDays = days),
                  ),
                  const SizedBox(height: 12),
                ],
                _DashboardTabs(
                  selected: _tabIndex,
                  onChanged: _selectTab,
                ),
                const SizedBox(height: 19),
                if (_tabIndex == 0) ..._buildOverview(),
                if (_tabIndex == 1) ..._buildIndicators(),
                if (_tabIndex == 2) ..._buildTasks(),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  List<Widget> _buildOverview() {
    final tasksTotal = widget.client.totalTasks;
    final tasksProgress = tasksTotal == 0
        ? 0.0
        : widget.client.completedTasks / tasksTotal;
    if (_trendIndicators.isNotEmpty &&
        !_trendIndicators.any((item) => item.id == _trendIndicatorId)) {
      _trendIndicatorId = _trendIndicators.first.id;
    }
    final trend = _trendIndicators
        .where((item) => item.id == _trendIndicatorId)
        .firstOrNull;

    return [
      if (trend == null)
        const _EmptyState(
          message: 'Agrega un indicador numérico o de escala para ver su tendencia.',
        )
      else
        AdvisorSurfaceCard(
          padding: const EdgeInsets.fromLTRB(14, 11, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${trend.name} · ${trend.currentDisplay}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AdvisorColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (_trendIndicators.length > 1)
                    PopupMenuButton<String>(
                      tooltip: 'Cambiar indicador del gráfico',
                      icon: const Icon(Icons.swap_vert_rounded, size: 20),
                      onSelected: (value) => setState(() => _trendIndicatorId = value),
                      itemBuilder: (context) => _trendIndicators
                          .map((item) => PopupMenuItem(
                                value: item.id,
                                child: Text(item.name),
                              ))
                          .toList(),
                    ),
                ],
              ),
              const SizedBox(height: 7),
              ProgressTrendChart(
                indicator: trend,
                height: 205,
                days: _periodDays == 0 ? null : _periodDays,
                lineColor: AdvisorColors.accent,
                textColor: AdvisorColors.secondary,
              ),
            ],
          ),
        ),
      const SizedBox(height: 18),
      SizedBox(
        height: 126,
        child: ListView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          children: [
            _OverviewShortcutCard(
              title: 'Indicadores',
              value: '$_trackingCount',
              caption: 'en seguimiento',
              icon: Icons.insights_outlined,
              onTap: () => _selectTab(1),
            ),
            const SizedBox(width: 10),
            _OverviewShortcutCard(
              title: 'Tareas',
              value: '${widget.client.completedTasks}/${widget.client.totalTasks}',
              caption: 'completadas',
              icon: Icons.check_circle_outline_rounded,
              progress: tasksProgress,
              onTap: () => _selectTab(2),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      const _PrivacyHint(),
    ];
  }

  List<Widget> _buildIndicators() => [
    const Text(
      'Indicadores',
      style: TextStyle(
        color: AdvisorColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    const SizedBox(height: 3),
    Text(
      '$_trackingCount en seguimiento · personalizados para este cliente',
      style: const TextStyle(color: AdvisorColors.secondary, fontSize: 13),
    ),
    const SizedBox(height: 12),
    Row(
      children: [
        const Spacer(),
        OutlinedButton.icon(
          onPressed: _showFilters,
          icon: const Icon(Icons.filter_list_rounded, size: 18),
          label: Text(_activeFilterCount == 0 ? 'Filtrar' : 'Filtrar · $_activeFilterCount'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AdvisorColors.accent,
            side: const BorderSide(color: AdvisorColors.border),
          ),
        ),
      ],
    ),
    const SizedBox(height: 13),
    if (_visibleIndicators.isEmpty)
      AdvisorSurfaceCard(
        child: Column(
          children: [
            const Icon(Icons.filter_alt_off_outlined, color: AdvisorColors.secondary),
            const SizedBox(height: 7),
            const Text('No hay indicadores con estos filtros.', textAlign: TextAlign.center),
            TextButton(
              onPressed: () => setState(() {
                _kindFilter = null;
                _statusFilter = 'tracking';
                _periodDays = 30;
              }),
              child: const Text('Limpiar filtros'),
            ),
          ],
        ),
      )
    else
      ..._visibleIndicators.map(
        (indicator) => _IndicatorCard(
          indicator: indicator,
          onTap: () => _openIndicator(indicator),
        ),
      ),
    const SizedBox(height: 8),
    const _PrivacyHint(),
  ];

  List<Widget> _buildTasks() => [
    const Text(
      'Tareas',
      style: TextStyle(
        color: AdvisorColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    const SizedBox(height: 3),
    const Text(
      'El trabajo acordado con este cliente.',
      style: TextStyle(color: AdvisorColors.secondary, fontSize: 13),
    ),
    const SizedBox(height: 14),
    if (widget.client.totalTasks == 0)
      const _EmptyState(message: 'No hay tareas asignadas todavía.')
    else
      AdvisorSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.client.planTitle,
              style: const TextStyle(
                color: AdvisorColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text('${widget.client.completedTasks} de ${widget.client.totalTasks} completadas'),
            const SizedBox(height: 9),
            LinearProgressIndicator(
              value: widget.client.completedTasks / widget.client.totalTasks,
              color: AdvisorColors.accent,
              backgroundColor: AdvisorColors.accentSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 10),
            const Text(
              'Las tareas conservan sus propios estados y se consultan por separado de los indicadores.',
              style: TextStyle(color: AdvisorColors.secondary, fontSize: 12),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _openTasks,
                icon: const Icon(Icons.open_in_new, size: 16),
                label: const Text('Abrir tareas'),
              ),
            ),
          ],
        ),
      ),
  ];

  int get _activeFilterCount =>
      (_kindFilter == null ? 0 : 1) + (_statusFilter == 'tracking' ? 0 : 1);
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.title, required this.onBack, required this.onAdd});
  final String title;
  final VoidCallback onBack;
  final VoidCallback? onAdd;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 54,
    child: Row(children: [
      IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18)),
      Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(color: AdvisorColors.ink, fontSize: 16, fontWeight: FontWeight.w700))),
      if (onAdd != null)
        IconButton(onPressed: onAdd, tooltip: 'Nuevo indicador', icon: const Icon(Icons.add_circle_outline_rounded, color: AdvisorColors.accent))
      else
        const SizedBox(width: 48),
    ]),
  );
}

class _DashboardTabs extends StatelessWidget {
  const _DashboardTabs({required this.selected, required this.onChanged});
  final int selected;
  final ValueChanged<int> onChanged;
  static const _labels = ['Resumen', 'Indicadores', 'Tareas'];
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(color: const Color(0xFFF2ECE8), borderRadius: BorderRadius.circular(14)),
    child: Row(children: List.generate(_labels.length, (index) => Expanded(
      child: InkWell(
        onTap: () => onChanged(index),
        borderRadius: BorderRadius.circular(11),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: selected == index ? AdvisorColors.accent : Colors.transparent, borderRadius: BorderRadius.circular(11)),
          child: Text(_labels[index], textAlign: TextAlign.center, style: TextStyle(color: selected == index ? Colors.white : AdvisorColors.ink, fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      ),
    ))),
  );
}

class _OverviewShortcutCard extends StatelessWidget {
  const _OverviewShortcutCard({
    required this.title,
    required this.value,
    required this.caption,
    required this.icon,
    required this.onTap,
    this.progress,
  });

  final String title;
  final String value;
  final String caption;
  final IconData icon;
  final VoidCallback onTap;
  final double? progress;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 205,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AdvisorSurfaceCard(
        padding: const EdgeInsets.fromLTRB(14, 11, 13, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AdvisorColors.accent, size: 17),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, size: 18, color: AdvisorColors.secondary),
              ],
            ),
            const Spacer(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: AdvisorColors.ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  caption,
                  style: const TextStyle(color: AdvisorColors.secondary, fontSize: 11),
                ),
              ],
            ),
            if (progress != null) ...[
              const SizedBox(height: 7),
              LinearProgressIndicator(
                value: progress!.clamp(0.0, 1.0).toDouble(),
                minHeight: 5,
                color: AdvisorColors.accent,
                backgroundColor: AdvisorColors.accentSoft,
                borderRadius: BorderRadius.circular(8),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.days, required this.onChanged});
  final int days;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AdvisorColors.border)),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<int>(
        value: days,
        isExpanded: true,
        icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
        items: const [7, 30, 90, 0].map((value) => DropdownMenuItem(value: value, child: Text(value == 0 ? 'Todo el historial' : '$value días', style: const TextStyle(fontSize: 12)))).toList(),
        onChanged: (value) { if (value != null) onChanged(value); },
      ),
    ),
  );
}

class _IndicatorFilter {
  const _IndicatorFilter(this.kind, this.status);
  final ProgressIndicatorKind? kind;
  final String status;
}

class _IndicatorFilterSheet extends StatefulWidget {
  const _IndicatorFilterSheet({
    required this.initialKind,
    required this.initialStatus,
  });

  final ProgressIndicatorKind? initialKind;
  final String initialStatus;

  @override
  State<_IndicatorFilterSheet> createState() => _IndicatorFilterSheetState();
}

class _IndicatorFilterSheetState extends State<_IndicatorFilterSheet> {
  late ProgressIndicatorKind? _kind = widget.initialKind;
  late String _status = widget.initialStatus;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filtros de indicadores',
            style: TextStyle(
              color: AdvisorColors.ink,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          const Text('Tipo de indicador', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 7),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              _filterChip('Todos', _kind == null, () => setState(() => _kind = null)),
              ...ProgressIndicatorKind.values.map(
                (kind) => _filterChip(
                  kind.label,
                  _kind == kind,
                  () => setState(() => _kind = kind),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Text('Estado', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 7),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              _filterChip('Todos', _status == 'all', () => setState(() => _status = 'all')),
              _filterChip('En seguimiento', _status == 'tracking', () => setState(() => _status = 'tracking')),
              _filterChip('Meta alcanzada', _status == 'goal', () => setState(() => _status = 'goal')),
              _filterChip('Pausado', _status == 'paused', () => setState(() => _status = 'paused')),
              _filterChip('Archivado', _status == 'archived', () => setState(() => _status = 'archived')),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    _kind = null;
                    _status = 'all';
                  }),
                  child: const Text('Limpiar'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
        child: AdvisorPrimaryButton(
                  label: 'Aplicar filtros',
                  onPressed: () => Navigator.pop(
                    context,
                    _IndicatorFilter(_kind, _status),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _filterChip(String label, bool selected, VoidCallback onTap) =>
      ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        selectedColor: AdvisorColors.accent,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: selected ? Colors.white : AdvisorColors.ink,
          fontSize: 12,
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
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      child: Row(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: AdvisorColors.accentSoft, borderRadius: BorderRadius.circular(13)), child: Icon(_kindIcon(indicator.kind), color: AdvisorColors.accent, size: 20)),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(indicator.name, style: const TextStyle(color: AdvisorColors.ink, fontSize: 14, fontWeight: FontWeight.w700))), if (indicator.isPaused) const _StateTag(label: 'Pausado')]),
          const SizedBox(height: 4),
          Text(indicator.currentDisplay, style: const TextStyle(color: AdvisorColors.ink, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(_indicatorCaption(indicator), style: const TextStyle(color: AdvisorColors.secondary, fontSize: 11)),
          if (indicator.kind == ProgressIndicatorKind.milestone)
            Padding(padding: const EdgeInsets.only(top: 8), child: _MilestoneStrip(indicator: indicator))
          else
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ProgressSparkline(
                indicator: indicator,
                color: AdvisorColors.accent,
              ),
            ),
        ])),
        const SizedBox(width: 3),
        const Icon(Icons.chevron_right_rounded, color: AdvisorColors.secondary),
      ]),
    ),
  );
}

class _MilestoneStrip extends StatelessWidget {
  const _MilestoneStrip({required this.indicator});
  final ClientProgressIndicator indicator;
  @override
  Widget build(BuildContext context) {
    final total = indicator.milestoneTotal ?? 0;
    return Row(children: List.generate(total, (index) => Expanded(child: Container(height: 6, margin: const EdgeInsets.only(right: 3), decoration: BoxDecoration(color: index < indicator.latestMilestones ? AdvisorColors.accent : AdvisorColors.accentSoft, borderRadius: BorderRadius.circular(6))))));
  }
}

class _StateTag extends StatelessWidget {
  const _StateTag({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: const Color(0xFFF0ECEA), borderRadius: BorderRadius.circular(10)), child: Text(label, style: const TextStyle(color: AdvisorColors.secondary, fontSize: 9)));
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => AdvisorSurfaceCard(padding: const EdgeInsets.all(18), child: Column(children: [const Icon(Icons.insights_outlined, size: 30, color: AdvisorColors.accent), const SizedBox(height: 8), Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AdvisorColors.secondary, fontSize: 12))]));
}

class _PrivacyHint extends StatelessWidget {
  const _PrivacyHint();
  @override
  Widget build(BuildContext context) => const Row(children: [Icon(Icons.lock_outline, size: 15, color: AdvisorColors.secondary), SizedBox(width: 6), Expanded(child: Text('Los indicadores solo son visibles para este cliente y su asesor.', style: TextStyle(color: AdvisorColors.secondary, fontSize: 11)))]);
}

IconData _kindIcon(ProgressIndicatorKind kind) => switch (kind) {
  ProgressIndicatorKind.number => Icons.show_chart_rounded,
  ProgressIndicatorKind.scale => Icons.stars_outlined,
  ProgressIndicatorKind.milestone => Icons.flag_outlined,
};

String _indicatorCaption(ClientProgressIndicator item) {
  if (item.isArchived) return 'Archivado';
  if (item.goalReached) return 'Meta alcanzada';
  if (item.kind == ProgressIndicatorKind.milestone) return 'Último avance · ${item.frequency}';
  return 'Inicial ${item.initialDisplay}${item.targetValue == null ? '' : ' · Meta ${item.formatValue(item.targetValue)}'}';
}
