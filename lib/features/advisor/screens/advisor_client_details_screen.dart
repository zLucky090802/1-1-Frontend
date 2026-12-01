import 'package:flutter/material.dart';

import '../../chat/screen/chat_room_screen.dart';
import '../models/advisor_client.dart';
import '../models/advisor_session.dart';
import '../widgets/advisor_ui_components.dart';
import 'advisor_plan_tasks_screen.dart';
import 'advisor_session_details_screen.dart';
import 'advisor_client_progress_dashboard_screen.dart';

class AdvisorClientDetailsScreen extends StatelessWidget {
  const AdvisorClientDetailsScreen({super.key, required this.client});

  final AdvisorClient client;

  void _openChat(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatRoomScreen(
          clientName: client.name,
          clientSpecialty: client.profession,
        ),
      ),
    );
  }

  void _openTasks(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdvisorPlanTasksScreen(
          clientName: client.name,
          planTitle: client.planTitle,
          completedTaskCount: client.completedTasks,
          totalTaskCount: client.totalTasks,
        ),
      ),
    );
  }

  void _openProgress(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdvisorClientProgressDashboardScreen(client: client),
      ),
    );
  }

  void _openNextSession(BuildContext context) {
    final startsAt = client.nextSessionAt;
    if (startsAt == null) return;
    final session = AdvisorSession(
      clientName: client.name,
      title: '${client.profession} · follow-up session',
      startsAt: startsAt,
      endsAt: startsAt.add(const Duration(minutes: 45)),
      description: 'Review recent progress and agree on next steps.',
      clientNotes: client.chatPreview,
      timeZone: client.timeZone,
      durationMinutes: 45,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdvisorSessionDetailsScreen(session: session),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = client.totalTasks == 0
        ? 0.0
        : client.completedTasks / client.totalTasks;

    return Scaffold(
      backgroundColor: AdvisorColors.canvas,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _ClientDetailsHeader(onBack: () => Navigator.pop(context)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      AdvisorAvatar(name: client.name, radius: 34),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              client.name,
                              style: const TextStyle(
                                color: AdvisorColors.ink,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              client.profession,
                              style: const TextStyle(
                                color: AdvisorColors.secondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _ClientStatusPill(active: client.isActive),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: AdvisorPrimaryButton(
                          label: 'Enviar mensaje',
                          onPressed: () => _openChat(context),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openProgress(context),
                          icon: const Icon(Icons.bar_chart_rounded, size: 17),
                          label: const Text('Ver progreso'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AdvisorColors.accent,
                            side: const BorderSide(color: AdvisorColors.accent),
                            minimumSize: const Size.fromHeight(46),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  AdvisorSectionHeader(
                    title: 'Próxima sesión',
                    actionLabel: client.nextSessionAt == null
                        ? null
                        : 'Ver sesión',
                    onAction: client.nextSessionAt == null
                        ? null
                        : () => _openNextSession(context),
                  ),
                  const SizedBox(height: 8),
                  AdvisorSurfaceCard(
                    padding: const EdgeInsets.all(13),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AdvisorColors.accentSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.calendar_month_outlined,
                            color: AdvisorColors.accent,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                client.nextSessionLabel,
                                style: const TextStyle(
                                  color: AdvisorColors.ink,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Zona horaria: ${client.timeZone}',
                                style: const TextStyle(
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
                  const SizedBox(height: 20),
                  const AdvisorSectionHeader(title: 'Historial de sesiones'),
                  const SizedBox(height: 7),
                  AdvisorSurfaceCard(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                    child: Column(
                      children: client.history
                          .asMap()
                          .entries
                          .map(
                            (entry) => _SessionHistoryRow(
                              item: entry.value,
                              isLast: entry.key == client.history.length - 1,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  AdvisorSectionHeader(
                    title: 'Planes y tareas',
                    actionLabel: 'Ver tareas',
                    onAction: () => _openTasks(context),
                  ),
                  const SizedBox(height: 7),
                  AdvisorSurfaceCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AdvisorColors.accentSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.spa_outlined,
                                color: AdvisorColors.accent,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                client.planTitle,
                                style: const TextStyle(
                                  color: AdvisorColors.ink,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Text(
                              '${client.completedTasks}/${client.totalTasks}',
                              style: const TextStyle(
                                color: AdvisorColors.accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 11),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 7,
                            backgroundColor: AdvisorColors.accentSoft,
                            valueColor: const AlwaysStoppedAnimation(
                              AdvisorColors.accent,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${client.completedTasks} de ${client.totalTasks} tareas completadas',
                          style: const TextStyle(
                            color: AdvisorColors.secondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  AdvisorSectionHeader(
                    title: 'Chat reciente',
                    actionLabel: 'Abrir chat',
                    onAction: () => _openChat(context),
                  ),
                  const SizedBox(height: 7),
                  InkWell(
                    onTap: () => _openChat(context),
                    borderRadius: BorderRadius.circular(16),
                    child: AdvisorSurfaceCard(
                      padding: const EdgeInsets.all(13),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AdvisorColors.accentSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.chat_bubble_outline_rounded,
                              color: AdvisorColors.accent,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              client.chatPreview,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AdvisorColors.ink,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AdvisorColors.secondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClientDetailsHeader extends StatelessWidget {
  const _ClientDetailsHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        onPressed: onBack,
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
      ),
      const Expanded(
        child: Text(
          'Detalle del cliente',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AdvisorColors.ink,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      const SizedBox(width: 48),
    ],
  );
}

class _ClientStatusPill extends StatelessWidget {
  const _ClientStatusPill({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: active ? AdvisorColors.successSoft : AdvisorColors.accentSoft,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      active ? 'Activa' : 'Inactiva',
      style: TextStyle(
        color: active ? AdvisorColors.success : AdvisorColors.accent,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _SessionHistoryRow extends StatelessWidget {
  const _SessionHistoryRow({required this.item, required this.isLast});

  final AdvisorClientSession item;
  final bool isLast;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 25,
          child: Column(
            children: [
              Icon(
                item.completed
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                size: 19,
                color: item.completed
                    ? AdvisorColors.accent
                    : AdvisorColors.secondary,
              ),
              if (!isLast)
                Expanded(
                  child: Container(width: 1.5, color: AdvisorColors.border),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    color: AdvisorColors.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.dateLabel,
                  style: const TextStyle(
                    color: AdvisorColors.secondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
