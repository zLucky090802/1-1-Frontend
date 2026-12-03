import 'package:flutter/material.dart';

import '../../advisor/models/advisor_session.dart';
import '../../advisor/screens/advisor_plan_tasks_screen.dart';
import '../../advisor/screens/advisor_session_details_screen.dart';
import '../../advisor/widgets/advisor_ui_components.dart';
import '../../chat/screen/chat_room_screen.dart';
import '../../plan/screens/plan_screen.dart';
import '../../plan/screens/session_details_page.dart';
import '../widgets/notification_item_card.dart';

enum _NotificationGroup { newItems, today, yesterday }

enum _NotificationDestination {
  none,
  advisorRequests,
  advisorSession,
  advisorChat,
  advisorTasks,
  clientSession,
  clientPlan,
}

class _AppNotification {
  _AppNotification({
    required this.text,
    required this.time,
    required this.group,
    required this.destination,
    this.imageUrl,
    this.icon,
    this.iconBgColor,
    this.iconColor,
    this.isUnread = false,
  });

  final String text;
  final String time;
  final _NotificationGroup group;
  final _NotificationDestination destination;
  final String? imageUrl;
  final IconData? icon;
  final Color? iconBgColor;
  final Color? iconColor;
  bool isUnread;
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key, this.isAdvisor = false});

  final bool isAdvisor;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late final List<_AppNotification> _notifications = widget.isAdvisor
      ? _advisorNotifications()
      : _clientNotifications();

  List<_AppNotification> get _newNotifications => _notifications
      .where((item) => item.group == _NotificationGroup.newItems && item.isUnread)
      .toList();

  List<_AppNotification> get _todayNotifications => _notifications
      .where(
        (item) =>
            item.group == _NotificationGroup.today ||
            (item.group == _NotificationGroup.newItems && !item.isUnread),
      )
      .toList();

  List<_AppNotification> get _yesterdayNotifications => _notifications
      .where((item) => item.group == _NotificationGroup.yesterday)
      .toList();

  Future<void> _openNotification(_AppNotification notification) async {
    if (notification.isUnread) {
      setState(() => notification.isUnread = false);
    }

    if (widget.isAdvisor) {
      switch (notification.destination) {
        case _NotificationDestination.advisorRequests:
          await Navigator.pushNamed(context, '/advisor/requests');
          break;
        case _NotificationDestination.advisorSession:
          await Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (_) => AdvisorSessionDetailsScreen(
                session: AdvisorSession.maria,
              ),
            ),
          );
          break;
        case _NotificationDestination.advisorChat:
          await Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (_) => const ChatRoomScreen(
                clientName: 'Sofía Torres',
                clientSpecialty: 'Orientación profesional',
              ),
            ),
          );
          break;
        case _NotificationDestination.advisorTasks:
          await Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (_) => const AdvisorPlanTasksScreen(
                clientName: 'Ana Martínez',
                planTitle: 'Plan de práctica profesional',
                completedTaskCount: 2,
                totalTaskCount: 4,
              ),
            ),
          );
          break;
        case _NotificationDestination.none:
        case _NotificationDestination.clientSession:
        case _NotificationDestination.clientPlan:
          break;
      }
      return;
    }

    switch (notification.destination) {
      case _NotificationDestination.clientSession:
        await Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => const SessionDetailsPage(
              advisorName: 'María Ríos · Coach nutricional',
              sessionTitle: 'Asesoría de seguimiento',
              dateLabel: 'Miércoles, 2 de diciembre · 10:00 a. m.',
            ),
          ),
        );
        break;
      case _NotificationDestination.clientPlan:
        await Navigator.push<void>(
          context,
          MaterialPageRoute(builder: (_) => const PlanPage()),
        );
        break;
      case _NotificationDestination.none:
      case _NotificationDestination.advisorRequests:
      case _NotificationDestination.advisorSession:
      case _NotificationDestination.advisorChat:
      case _NotificationDestination.advisorTasks:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final background = widget.isAdvisor
        ? AdvisorColors.canvas
        : const Color(0xFFF9F6F0);
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Row(
              children: [
                Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: IconButton(
                    tooltip: 'Volver',
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                    color: widget.isAdvisor
                        ? AdvisorColors.ink
                        : const Color(0xFF4A3C38),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  'Notifications',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: widget.isAdvisor
                        ? AdvisorColors.ink
                        : const Color(0xFF4A3C38),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_notifications.isEmpty)
              const _NotificationsEmptyState()
            else ...[
              _NotificationSection(
                title: 'New',
                notifications: _newNotifications,
                onTap: _openNotification,
              ),
              _NotificationSection(
                title: 'Today',
                notifications: _todayNotifications,
                onTap: _openNotification,
              ),
              _NotificationSection(
                title: 'Yesterday',
                notifications: _yesterdayNotifications,
                onTap: _openNotification,
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: widget.isAdvisor
          ? AdvisorBottomNavigation(
              currentIndex: 0,
              onTap: (index) {
                switch (index) {
                  case 0:
                    Navigator.pushReplacementNamed(context, '/advisor/home');
                    break;
                  case 1:
                    Navigator.pushReplacementNamed(context, '/advisor/agenda');
                    break;
                  case 2:
                    Navigator.pushNamed(context, '/advisor/chats');
                    break;
                  case 3:
                    Navigator.pushNamed(context, '/advisor/clients');
                    break;
                  case 4:
                    Navigator.pushReplacementNamed(context, '/advisor/account');
                    break;
                }
              },
            )
          : null,
    );
  }

  List<_AppNotification> _advisorNotifications() => [
    _AppNotification(
      text: 'Laura Gómez solicitó una sesión para el 4 dic · 10:00 a. m.',
      time: 'Ahora',
      group: _NotificationGroup.newItems,
      destination: _NotificationDestination.advisorRequests,
      imageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
      isUnread: true,
    ),
    _AppNotification(
      text: 'Sofía Torres te envió un mensaje sobre su próxima sesión.',
      time: 'Hace 10 min',
      group: _NotificationGroup.newItems,
      destination: _NotificationDestination.advisorChat,
      imageUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=150',
      isUnread: true,
    ),
    _AppNotification(
      text: 'Tu sesión con María Ríos empieza en 30 min · Bogotá (UTC−5).',
      time: 'Hace 2 h',
      group: _NotificationGroup.today,
      destination: _NotificationDestination.advisorSession,
      imageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
    ),
    _AppNotification(
      text: 'Ana Martínez completó “Preparar material para la sesión”.',
      time: 'Hace 3 h',
      group: _NotificationGroup.today,
      destination: _NotificationDestination.advisorTasks,
      icon: Icons.check_rounded,
      iconBgColor: AdvisorColors.successSoft,
      iconColor: AdvisorColors.success,
    ),
    _AppNotification(
      text: 'Andrés López solicitó cambiar el horario de su sesión.',
      time: 'Ayer · 4:30 p. m.',
      group: _NotificationGroup.yesterday,
      destination: _NotificationDestination.advisorRequests,
      imageUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
    ),
  ];

  List<_AppNotification> _clientNotifications() => [
    _AppNotification(
      text: 'Your video call with Maria is starting soon; get ready to join the room.',
      time: 'now',
      group: _NotificationGroup.newItems,
      destination: _NotificationDestination.clientSession,
      imageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
      isUnread: true,
    ),
    _AppNotification(
      text: 'Ana has updated your weekly activities with a newly assigned plan.',
      time: '10m ago',
      group: _NotificationGroup.newItems,
      destination: _NotificationDestination.clientPlan,
      imageUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=150',
      isUnread: true,
    ),
    for (var index = 0; index < 3; index++)
      _AppNotification(
        text: "You're on a great streak this week—don't forget to check off your remaining tasks.",
        time: '${index + 2}h ago',
        group: _NotificationGroup.today,
        destination: _NotificationDestination.clientPlan,
        icon: Icons.star_rounded,
        iconBgColor: const Color(0xFFFFEFA8),
        iconColor: const Color(0xFFF5A623),
      ),
    _AppNotification(
      text: 'Ana has updated your weekly activities with a newly assigned plan.',
      time: 'Yesterday',
      group: _NotificationGroup.yesterday,
      destination: _NotificationDestination.clientPlan,
      imageUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=150',
    ),
    _AppNotification(
      text: 'Your video call with Maria is starting soon; get ready to join the room.',
      time: 'Yesterday',
      group: _NotificationGroup.yesterday,
      destination: _NotificationDestination.clientSession,
      imageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
      isUnread: true,
    ),
  ];
}

class _NotificationSection extends StatelessWidget {
  const _NotificationSection({
    required this.title,
    required this.notifications,
    required this.onTap,
  });

  final String title;
  final List<_AppNotification> notifications;
  final ValueChanged<_AppNotification> onTap;

  @override
  Widget build(BuildContext context) {
    if (notifications.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != 'New') const SizedBox(height: 20),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF4A3C38),
          ),
        ),
        const SizedBox(height: 8),
        ...notifications.map(
          (notification) => NotificationItemCard(
            imageUrl: notification.imageUrl,
            icon: notification.icon,
            iconBgColor: notification.iconBgColor,
            iconColor: notification.iconColor,
            text: notification.text,
            time: notification.time,
            isUnread: notification.isUnread,
            onTap: () => onTap(notification),
          ),
        ),
      ],
    );
  }
}

class _NotificationsEmptyState extends StatelessWidget {
  const _NotificationsEmptyState();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 70, horizontal: 24),
    child: Column(
      children: [
        Icon(Icons.notifications_none_rounded, size: 50, color: Colors.grey.shade400),
        const SizedBox(height: 12),
        const Text(
          "You're all caught up",
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 5),
        const Text(
          'New updates will appear here.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 13),
        ),
      ],
    ),
  );
}
