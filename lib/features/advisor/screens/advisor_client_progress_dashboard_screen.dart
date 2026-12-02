import 'package:flutter/material.dart';

import '../models/advisor_follow_up_task.dart';
import '../../progress/data/client_progress_demo_store.dart';
import '../../progress/models/client_progress_indicator.dart';
import '../../progress/screens/progress_indicator_details_screen.dart';
import '../../progress/widgets/progress_trend_chart.dart';
import '../models/advisor_client.dart';
import '../widgets/advisor_ui_components.dart';
import 'advisor_client_progress_screen.dart';
import 'advisor_plan_tasks_screen.dart';
import 'advisor_task_editor_screen.dart';

enum _ClientTaskFilter { all, pending, inProgress, completed }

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
  late final List<AdvisorFollowUpTask> _clientTasks =
      _sampleClientTasks(widget.client);
  _ClientTaskFilter _taskFilter = _ClientTaskFilter.all;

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

  Future<void> _openTasks() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => AdvisorPlanTasksScreen(
          clientName: widget.client.name,
          planTitle: widget.client.planTitle,
          completedTaskCount: widget.client.completedTasks,
          totalTaskCount: widget.client.totalTasks,
          initialTasks: _clientTasks,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  List<AdvisorFollowUpTask> get _filteredClientTasks => _clientTasks.where((task) {
    return switch (_taskFilter) {
      _ClientTaskFilter.all => true,
      _ClientTaskFilter.pending =>
        task.status == AdvisorTaskStatus.active && task.completedSteps == 0,
      _ClientTaskFilter.inProgress =>
        task.status == AdvisorTaskStatus.active && task.completedSteps > 0,
      _ClientTaskFilter.completed => task.status == AdvisorTaskStatus.completed,
    };
  }).toList();

  Future<void> _createClientTask() async {
    final task = await Navigator.push<AdvisorFollowUpTask>(
      context,
      MaterialPageRoute(
        builder: (_) => AdvisorTaskEditorScreen(clientName: widget.client.name),
      ),
    );
    if (task == null || !mounted) return;
    setState(() {
      _clientTasks.insert(0, task);
      _taskFilter = _ClientTaskFilter.all;
    });
  }

  Future<void> _editClientTask(AdvisorFollowUpTask task) async {
    final updated = await Navigator.push<AdvisorFollowUpTask>(
      context,
      MaterialPageRoute(
        builder: (_) => AdvisorTaskEditorScreen(
          task: task,
          clientName: widget.client.name,
        ),
      ),
    );
    if (updated == null || !mounted) return;
    setState(() {
      final index = _clientTasks.indexWhere((item) => item.id == updated.id);
      if (index != -1) _clientTasks[index] = updated;
    });
  }

  Future<void> _removeClientTask(AdvisorFollowUpTask task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Retirar tarea'),
        content: Text('¿Quieres retirar “${task.title}” del plan de ${widget.client.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Conservar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Retirar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _clientTasks.removeWhere((item) => item.id == task.id));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('La tarea se retiró del plan.')),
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

  List<Widget> _buildTasks() {
    final completedCount = _clientTasks
        .where((task) => task.status == AdvisorTaskStatus.completed)
        .length;
    final totalCount = _clientTasks.length;
    final progress = totalCount == 0 ? 0.0 : completedCount / totalCount;

    return [
      Row(
        children: [
          const Expanded(
            child: Text(
              'Tareas',
              style: TextStyle(
                color: AdvisorColors.ink,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Material(
            color: AdvisorColors.accent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: _createClientTask,
              borderRadius: BorderRadius.circular(14),
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(Icons.add_rounded, color: Colors.white, size: 25),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 13),
      _ClientTaskFilters(
        selected: _taskFilter,
        onSelected: (filter) => setState(() => _taskFilter = filter),
      ),
      const SizedBox(height: 16),
      InkWell(
        onTap: _openTasks,
        borderRadius: BorderRadius.circular(18),
        child: AdvisorSurfaceCard(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AdvisorColors.accentSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.track_changes_rounded, color: AdvisorColors.accent),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.client.planTitle,
                      style: const TextStyle(
                        color: AdvisorColors.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '$completedCount de $totalCount tareas completadas',
                      style: const TextStyle(color: AdvisorColors.secondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AdvisorColors.secondary),
            ],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(2, 9, 2, 0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            color: AdvisorColors.accent,
            backgroundColor: AdvisorColors.accentSoft,
          ),
        ),
      ),
      const SizedBox(height: 17),
      if (_filteredClientTasks.isEmpty)
        _ClientTasksEmptyState(
          filter: _taskFilter,
          onCreate: _createClientTask,
        )
      else
        ..._filteredClientTasks.map(
          (task) => Padding(
            padding: const EdgeInsets.only(bottom: 11),
            child: _ClientProgressTaskCard(
              task: task,
              clientName: widget.client.name,
              onTap: () => _editClientTask(task),
              onEdit: () => _editClientTask(task),
              onRemove: () => _removeClientTask(task),
            ),
          ),
        ),
      const SizedBox(height: 8),
      const _PrivacyHint(),
    ];
  }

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

class _ClientTaskFilters extends StatelessWidget {
  const _ClientTaskFilters({required this.selected, required this.onSelected});

  final _ClientTaskFilter selected;
  final ValueChanged<_ClientTaskFilter> onSelected;

  static const _options = [
    (_ClientTaskFilter.all, 'Todas'),
    (_ClientTaskFilter.pending, 'Pendientes'),
    (_ClientTaskFilter.inProgress, 'En curso'),
    (_ClientTaskFilter.completed, 'Completadas'),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: _options.map((option) {
        final isSelected = selected == option.$1;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(option.$2),
            selected: isSelected,
            onSelected: (_) => onSelected(option.$1),
            showCheckmark: false,
            selectedColor: AdvisorColors.accent,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: isSelected ? AdvisorColors.accent : AdvisorColors.border,
            ),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : AdvisorColors.ink,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        );
      }).toList(),
    ),
  );
}

class _ClientProgressTaskCard extends StatelessWidget {
  const _ClientProgressTaskCard({
    required this.task,
    required this.clientName,
    required this.onTap,
    required this.onEdit,
    required this.onRemove,
  });

  final AdvisorFollowUpTask task;
  final String clientName;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  bool get _isCompleted => task.status == AdvisorTaskStatus.completed;
  bool get _isDraft => task.status == AdvisorTaskStatus.draft;
  bool get _isInProgress =>
      task.status == AdvisorTaskStatus.active && task.completedSteps > 0;
  double get _stepProgress => task.steps.isEmpty
      ? 0
      : (task.completedSteps / task.steps.length).clamp(0.0, 1.0).toDouble();
  String get _status => _isCompleted
      ? 'Completada'
      : _isDraft
      ? 'Borrador'
      : _isInProgress
      ? 'En curso'
      : 'Pendiente';

  @override
  Widget build(BuildContext context) {
    final stateColor = _isCompleted
        ? AdvisorColors.success
        : _isInProgress
        ? const Color(0xFFB77623)
        : AdvisorColors.secondary;
    final stateBackground = _isCompleted
        ? AdvisorColors.successSoft
        : _isInProgress
        ? const Color(0xFFFFF0D8)
        : const Color(0xFFF2ECE8);
    final icon = _isCompleted
        ? Icons.check_rounded
        : _isInProgress
        ? Icons.play_arrow_rounded
        : _isDraft
        ? Icons.edit_note_rounded
        : Icons.calendar_month_outlined;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AdvisorSurfaceCard(
        padding: const EdgeInsets.fromLTRB(13, 13, 8, 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: stateBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: stateColor, size: 21),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          task.title,
                          style: const TextStyle(
                            color: AdvisorColors.ink,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      _ClientTaskStatusPill(
                        label: _status,
                        color: stateColor,
                        background: stateBackground,
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _isCompleted
                        ? 'Completada · ${_taskDate(task.dueDate)}'
                        : 'Vence ${_taskDate(task.dueDate)}',
                    style: const TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 12,
                    ),
                  ),
                  if (task.steps.isNotEmpty && !_isCompleted) ...[
                    const SizedBox(height: 9),
                    Text(
                      '${task.completedSteps} de ${task.steps.length} pasos',
                      style: const TextStyle(
                        color: AdvisorColors.secondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _isDraft ? 0 : _stepProgress,
                        minHeight: 5,
                        color: stateColor,
                        backgroundColor: stateBackground,
                      ),
                    ),
                  ],
                  if (_isInProgress) ...[
                    const SizedBox(height: 6),
                    Text(
                      '$clientName reportó avance hoy',
                      style: const TextStyle(
                        color: AdvisorColors.secondary,
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  if (task.resources.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 5,
                      children: task.resources.map(_ClientTaskResourcePill.new).toList(),
                    ),
                  ],
                ],
              ),
            ),
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 140),
              icon: const Icon(Icons.more_vert_rounded, size: 20),
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'remove') onRemove();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Editar tarea')),
                PopupMenuItem(value: 'remove', child: Text('Retirar tarea')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ClientTaskStatusPill extends StatelessWidget {
  const _ClientTaskStatusPill({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700),
    ),
  );
}

class _ClientTaskResourcePill extends StatelessWidget {
  const _ClientTaskResourcePill(this.resource);
  final AdvisorTaskResource resource;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: AdvisorColors.accentSoft.withValues(alpha: .72),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          resource.kind == AdvisorResourceKind.video
              ? Icons.play_circle_outline_rounded
              : Icons.attach_file_rounded,
          size: 14,
          color: AdvisorColors.accent,
        ),
        const SizedBox(width: 5),
        Text(
          resource.name,
          style: const TextStyle(color: AdvisorColors.ink, fontSize: 11),
        ),
      ],
    ),
  );
}

class _ClientTasksEmptyState extends StatelessWidget {
  const _ClientTasksEmptyState({required this.filter, required this.onCreate});

  final _ClientTaskFilter filter;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => AdvisorSurfaceCard(
    padding: const EdgeInsets.all(20),
    child: Column(
      children: [
        const Icon(Icons.checklist_rounded, color: AdvisorColors.accent, size: 32),
        const SizedBox(height: 8),
        Text(
          filter == _ClientTaskFilter.all
              ? 'Aún no hay tareas para este cliente.'
              : 'No hay tareas en este estado.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AdvisorColors.ink, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        const Text(
          'Asigna una tarea para continuar el seguimiento.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AdvisorColors.secondary, fontSize: 12),
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: onCreate,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Nueva tarea'),
        ),
      ],
    ),
  );
}

List<AdvisorFollowUpTask> _sampleClientTasks(AdvisorClient client) {
  final now = DateTime.now();
  final prototypes = client.name.startsWith('Dan')
      ? [
          AdvisorFollowUpTask(
            id: 'daniel_goal',
            title: 'Definir objetivo del mes',
            description: 'Acordar el foco de trabajo para este mes.',
            steps: ['Elegir un objetivo concreto'],
            dueDate: now.subtract(const Duration(days: 11)),
            status: AdvisorTaskStatus.completed,
            resources: const [
              AdvisorTaskResource(name: 'Guía PDF', kind: AdvisorResourceKind.file),
            ],
            completedSteps: 1,
          ),
          AdvisorFollowUpTask(
            id: 'daniel_presentation',
            title: 'Practicar presentación de 3 min',
            description: 'Ensayar una presentación breve y registrar una reflexión.',
            steps: ['Elegir tema', 'Preparar estructura', 'Practicar', 'Registrar reflexión'],
            dueDate: now.add(const Duration(days: 4)),
            status: AdvisorTaskStatus.active,
            completedSteps: 2,
          ),
          AdvisorFollowUpTask(
            id: 'daniel_session_material',
            title: 'Preparar material para la próxima sesión',
            description: 'Reunir los ejemplos que quieras revisar con tu asesor.',
            steps: [],
            dueDate: now.add(const Duration(days: 7)),
            status: AdvisorTaskStatus.active,
            resources: const [
              AdvisorTaskResource(
                name: 'Video de referencia',
                kind: AdvisorResourceKind.video,
              ),
            ],
          ),
          AdvisorFollowUpTask(
            id: 'daniel_reflection',
            title: 'Registrar reflexión de la semana',
            description: 'Anotar qué funcionó y qué quieres seguir practicando.',
            steps: ['Escribir reflexión'],
            dueDate: now.subtract(const Duration(days: 3)),
            status: AdvisorTaskStatus.completed,
            completedSteps: 1,
          ),
        ]
      : AdvisorFollowUpTask.samples(clientName: client.name);

  final total = client.totalTasks.clamp(0, 20).toInt();
  final completedTarget = client.completedTasks.clamp(0, total).toInt();
  var completedAssigned = 0;
  return List<AdvisorFollowUpTask>.generate(total, (index) {
    final prototype = prototypes[index % prototypes.length];
    final shouldBeCompleted =
        (index == 0 && completedTarget > 0) ||
        (index >= 3 && completedAssigned < completedTarget) ||
        (index == 2 && completedAssigned < completedTarget && total < 4) ||
        (index == 1 && total == completedTarget);
    final isProgress =
        index == 1 && total > 1 && completedTarget < total;
    final isCompleted = shouldBeCompleted && completedAssigned < completedTarget;
    if (isCompleted) completedAssigned++;
    final status = isCompleted
        ? AdvisorTaskStatus.completed
        : prototype.status == AdvisorTaskStatus.draft && index >= 3
        ? AdvisorTaskStatus.draft
        : AdvisorTaskStatus.active;
    final steps = List<String>.of(prototype.steps);
    final completedSteps = isCompleted
        ? steps.length
        : isProgress
        ? (steps.length < 2 ? steps.length : 2)
        : 0;
    final dueDate = isCompleted
        ? now.subtract(Duration(days: 11 - index))
        : now.add(Duration(days: index == 1 ? 4 : 7 + index));
    return AdvisorFollowUpTask(
      id: '${client.id}_${prototype.id}_$index',
      title: prototype.title,
      description: prototype.description,
      steps: steps,
      dueDate: dueDate,
      status: status,
      resources: List.of(prototype.resources),
      completedSteps: completedSteps,
    );
  });
}

const _taskMonthNames = [
  '', 'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

String _taskDate(DateTime date) => '${date.day} ${_taskMonthNames[date.month]}';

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
