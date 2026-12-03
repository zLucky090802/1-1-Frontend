import 'package:flutter/material.dart';

import '../models/advisor_follow_up_task.dart';
import '../widgets/advisor_ui_components.dart';
import 'advisor_agenda_screen.dart';
import 'advisor_task_editor_screen.dart';

class AdvisorPlanTasksScreen extends StatefulWidget {
  const AdvisorPlanTasksScreen({
    super.key,
    this.clientName = 'María Ríos',
    this.planTitle = 'Plan de bienestar',
    this.completedTaskCount = 3,
    this.totalTaskCount = 5,
    this.initialTasks,
  });

  final String clientName;
  final String planTitle;
  final int completedTaskCount;
  final int totalTaskCount;
  final List<AdvisorFollowUpTask>? initialTasks;

  @override
  State<AdvisorPlanTasksScreen> createState() => _AdvisorPlanTasksScreenState();
}

class _AdvisorPlanTasksScreenState extends State<AdvisorPlanTasksScreen> {
  late final List<AdvisorFollowUpTask> _tasks =
      widget.initialTasks ??
      AdvisorFollowUpTask.samples(clientName: widget.clientName);
  AdvisorTaskStatus _filter = AdvisorTaskStatus.active;

  List<AdvisorFollowUpTask> get _visibleTasks =>
      _tasks.where((task) => task.status == _filter).toList();

  int get _completedCount => widget.initialTasks == null
      ? widget.completedTaskCount
      : _tasks.where((task) => task.status == AdvisorTaskStatus.completed).length;

  int get _totalCount => widget.initialTasks == null
      ? widget.totalTaskCount
      : _tasks.length;

  Future<void> _createTask() async {
    final task = await Navigator.push<AdvisorFollowUpTask>(
      context,
      MaterialPageRoute(
        builder: (_) => AdvisorTaskEditorScreen(clientName: widget.clientName),
      ),
    );
    if (task == null || !mounted) return;
    setState(() {
      _tasks.insert(0, task);
      _filter = task.status;
    });
  }

  Future<void> _editTask(AdvisorFollowUpTask task) async {
    final updated = await Navigator.push<AdvisorFollowUpTask>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AdvisorTaskEditorScreen(task: task, clientName: widget.clientName),
      ),
    );
    if (updated == null || !mounted) return;
    setState(() {
      final index = _tasks.indexWhere((item) => item.id == updated.id);
      if (index >= 0) _tasks[index] = updated;
      _filter = updated.status;
    });
  }

  void _removeTask(AdvisorFollowUpTask task) {
    setState(() => _tasks.removeWhere((item) => item.id == task.id));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('La tarea se retiró del plan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _totalCount == 0
        ? 0.0
        : _completedCount / _totalCount;

    return Scaffold(
      backgroundColor: AdvisorColors.canvas,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Planes y tareas',
                          style: TextStyle(
                            color: AdvisorColors.ink,
                            fontSize: 27,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _RoundIconButton(
                        icon: Icons.add_rounded,
                        onTap: _createTask,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Seguimiento para tus clientes',
                    style: TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      AdvisorAvatar(name: widget.clientName, radius: 27),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.clientName,
                              style: TextStyle(
                                color: AdvisorColors.ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Cliente desde mar 2025',
                              style: TextStyle(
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
                  AdvisorSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AdvisorColors.accentSoft,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.spa_outlined,
                                color: AdvisorColors.accent,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.planTitle,
                                    style: TextStyle(
                                      color: AdvisorColors.ink,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '$_completedCount de $_totalCount tareas completadas',
                                    style: const TextStyle(
                                      color: AdvisorColors.secondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: AdvisorColors.accentSoft,
                            valueColor: const AlwaysStoppedAnimation(
                              AdvisorColors.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _FilterChips(
                    selected: _filter,
                    onSelected: (value) => setState(() => _filter = value),
                  ),
                  const SizedBox(height: 20),
                  AdvisorSectionHeader(
                    title: switch (_filter) {
                      AdvisorTaskStatus.active => 'Tareas activas',
                      AdvisorTaskStatus.draft => 'Borradores',
                      AdvisorTaskStatus.completed => 'Completadas',
                    },
                  ),
                  const SizedBox(height: 10),
                  if (_visibleTasks.isEmpty)
                    _EmptyTasksCard(onCreate: _createTask)
                  else
                    ..._visibleTasks.map(
                      (task) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _TaskCard(
                          task: task,
                          onTap: () => _editTask(task),
                          onEdit: () => _editTask(task),
                          onRemove: () => _removeTask(task),
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  AdvisorPrimaryButton(
                    label: 'Nueva tarea',
                    onPressed: _createTask,
                  ),
                  const SizedBox(height: 20),
                ]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AdvisorBottomNavigation(
        currentIndex: 3,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/advisor/home');
              break;
            case 1:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const AdvisorAgendaScreen()),
              );
              break;
            case 2:
              Navigator.pushNamed(context, '/advisor/chats');
              break;
            case 3:
              Navigator.pushNamed(context, '/advisor/clients');
              break;
            case 4:
              Navigator.pushNamed(context, '/advisor/account');
              break;
          }
        },
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onSelected});

  final AdvisorTaskStatus selected;
  final ValueChanged<AdvisorTaskStatus> onSelected;

  @override
  Widget build(BuildContext context) {
    const options = [
      (AdvisorTaskStatus.active, 'Activas'),
      (AdvisorTaskStatus.draft, 'Borradores'),
      (AdvisorTaskStatus.completed, 'Completadas'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((option) {
          final isSelected = selected == option.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(option.$2),
              selected: isSelected,
              onSelected: (_) => onSelected(option.$1),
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
              showCheckmark: false,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.onTap,
    required this.onEdit,
    required this.onRemove,
  });

  final AdvisorFollowUpTask task;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isCompleted = task.status == AdvisorTaskStatus.completed;
    final isDraft = task.status == AdvisorTaskStatus.draft;
    final progress = task.steps.isEmpty
        ? 0.0
        : (task.completedSteps / task.steps.length).clamp(0.0, 1.0);
    final status = isCompleted
        ? 'Completada'
        : isDraft
        ? 'Borrador'
        : task.completedSteps > 0
        ? 'En progreso'
        : 'Pendiente';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AdvisorSurfaceCard(
        padding: const EdgeInsets.fromLTRB(14, 13, 8, 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Icon(
                isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isCompleted
                    ? AdvisorColors.success
                    : AdvisorColors.secondary,
                size: 22,
              ),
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
                      const SizedBox(width: 6),
                      _StatusPill(label: status, completed: isCompleted),
                      PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 140),
                        icon: const Icon(Icons.more_vert, size: 20),
                        onSelected: (value) {
                          if (value == 'edit') onEdit();
                          if (value == 'remove') onRemove();
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Editar')),
                          PopupMenuItem(
                            value: 'remove',
                            child: Text('Retirar tarea'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Vence ${_dateLabel(task.dueDate)}',
                    style: const TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 12,
                    ),
                  ),
                  if (task.steps.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      '${task.completedSteps} de ${task.steps.length} pasos completados',
                      style: const TextStyle(
                        color: AdvisorColors.secondary,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: LinearProgressIndicator(
                        value: isDraft ? 0 : progress,
                        minHeight: 5,
                        backgroundColor: AdvisorColors.accentSoft,
                        valueColor: AlwaysStoppedAnimation(
                          isCompleted
                              ? AdvisorColors.success
                              : AdvisorColors.accent,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 7),
                  if (task.resources.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 5,
                      children: task.resources.map(_ResourcePill.new).toList(),
                    )
                  else
                    const Text(
                      'Sin recursos',
                      style: TextStyle(
                        color: AdvisorColors.secondary,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, this.completed = false});

  final String label;
  final bool completed;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: completed ? AdvisorColors.successSoft : AdvisorColors.accentSoft,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: completed ? AdvisorColors.success : AdvisorColors.accent,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _ResourcePill extends StatelessWidget {
  const _ResourcePill(this.resource);

  final AdvisorTaskResource resource;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: AdvisorColors.accentSoft.withValues(alpha: 0.75),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          resource.kind == AdvisorResourceKind.video
              ? Icons.play_circle_outline
              : Icons.description_outlined,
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

class _EmptyTasksCard extends StatelessWidget {
  const _EmptyTasksCard({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => AdvisorSurfaceCard(
    child: Column(
      children: [
        const Icon(
          Icons.checklist_rounded,
          color: AdvisorColors.accent,
          size: 32,
        ),
        const SizedBox(height: 8),
        const Text(
          'Aún no hay tareas en esta sección.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AdvisorColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Crea una tarea para continuar el seguimiento.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AdvisorColors.secondary, fontSize: 12),
        ),
        TextButton(onPressed: onCreate, child: const Text('Crear tarea')),
      ],
    ),
  );
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AdvisorColors.accent,
    borderRadius: BorderRadius.circular(15),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: const SizedBox(
        width: 46,
        height: 46,
        child: Icon(Icons.add_rounded, color: Colors.white, size: 27),
      ),
    ),
  );
}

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
