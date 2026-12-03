import 'package:flutter/material.dart';

import '../data/advisor_booking_demo_store.dart';
import '../../notifications/screen/notifications_page.dart';
import '../models/advisor_session.dart';
import '../models/advisor_booking_request.dart';
import '../widgets/advisor_booking_request_card.dart';
import '../widgets/advisor_ui_components.dart';
import 'advisor_agenda_screen.dart';
import 'advisor_propose_time_screen.dart';
import 'advisor_session_details_screen.dart';

class AdvisorHomeScreen extends StatefulWidget {
  const AdvisorHomeScreen({super.key});

  @override
  State<AdvisorHomeScreen> createState() => _AdvisorHomeScreenState();
}

class _AdvisorHomeScreenState extends State<AdvisorHomeScreen> {
  bool get _hasPendingRequest =>
      AdvisorBookingDemoStore.statusFor(AdvisorBookingRequest.laura) == 'pending';

  @override
  void initState() {
    super.initState();
    AdvisorBookingDemoStore.revision.addListener(_refreshBookingState);
  }

  @override
  void dispose() {
    AdvisorBookingDemoStore.revision.removeListener(_refreshBookingState);
    super.dispose();
  }

  void _refreshBookingState() {
    if (mounted) setState(() {});
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openProfileSetup() {
    Navigator.pushNamed(context, '/advisor/account');
  }

  void _openAgenda() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdvisorAgendaScreen()),
    );
  }

  void _openRequests() {
    Navigator.pushNamed(context, '/advisor/requests');
  }

  Future<void> _proposeTime() async {
    final sent = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AdvisorProposeTimeScreen(request: AdvisorBookingRequest.laura),
      ),
    );
    if (sent != true || !mounted) return;
    setState(() => AdvisorBookingDemoStore.updateStatus(
          AdvisorBookingRequest.laura,
          'proposal',
        ));
    _showMessage('Time proposal sent. Waiting for client confirmation.');
  }

  void _acceptRequest(AdvisorBookingRequest request) {
    final session = AdvisorBookingDemoStore.accept(request);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdvisorAgendaScreen(highlightedSession: session),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  _AdvisorHomeHeader(
                    onNotificationsTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationsPage(isAdvisor: true),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _TodaySummaryCard(
                    sessionCount: 2,
                    nextSessionIn: '30 min',
                  ),
                  const SizedBox(height: 24),
                  AdvisorSectionHeader(
                    title: 'Pending requests',
                    actionLabel: 'See all',
                    onAction: _openRequests,
                  ),
                  const SizedBox(height: 10),
                  if (_hasPendingRequest)
                    AdvisorBookingRequestCard(
                      compact: true,
                      request: AdvisorBookingRequest.laura,
                      onAccept: () => _acceptRequest(AdvisorBookingRequest.laura),
                      onProposeTime: _proposeTime,
                      onDecline: () {
                        AdvisorBookingDemoStore.updateStatus(
                          AdvisorBookingRequest.laura,
                          'declined',
                        );
                        _showMessage('Request declined.');
                      },
                    )
                  else
                    const _EmptyRequestCard(),
                  const SizedBox(height: 24),
                  AdvisorSectionHeader(
                    title: 'Upcoming sessions',
                    actionLabel: 'View agenda',
                    onAction: _openAgenda,
                  ),
                  const SizedBox(height: 10),
                  const _UpcomingSessionCard(
                    clientName: 'Maria Rios',
                    schedule: 'Today - 10:00 AM',
                  ),
                  const SizedBox(height: 10),
                  const _UpcomingSessionCard(
                    clientName: 'Andres Lopez',
                    schedule: 'Today - 12:00 PM',
                  ),
                  const SizedBox(height: 20),
                ]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AdvisorBottomNavigation(
        currentIndex: 0,
        onTap: (index) {
          switch (index) {
            case 0:
              break;
            case 1:
              _openAgenda();
              break;
            case 2:
              Navigator.pushNamed(context, '/advisor/chats');
              break;
            case 3:
              Navigator.pushNamed(context, '/advisor/clients');
              break;
            case 4:
              _openProfileSetup();
              break;
          }
        },
      ),
    );
  }
}

class _AdvisorHomeHeader extends StatelessWidget {
  const _AdvisorHomeHeader({required this.onNotificationsTap});

  final VoidCallback onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AdvisorAvatar(name: 'Daniel Espitia', radius: 27),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello,',
                style: TextStyle(color: AdvisorColors.secondary, fontSize: 13),
              ),
              SizedBox(height: 1),
              Text(
                'Daniel',
                style: TextStyle(
                  color: AdvisorColors.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: Colors.white,
          shape: const CircleBorder(),
          elevation: 2,
          shadowColor: AdvisorColors.ink.withValues(alpha: 0.12),
          child: IconButton(
            tooltip: 'Notificaciones',
            onPressed: onNotificationsTap,
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AdvisorColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _TodaySummaryCard extends StatelessWidget {
  const _TodaySummaryCard({
    required this.sessionCount,
    required this.nextSessionIn,
  });

  final int sessionCount;
  final String nextSessionIn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      decoration: BoxDecoration(
        color: const Color(0xFFF9E9E0),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFF4D8CA),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.calendar_month_outlined,
              color: AdvisorColors.accent,
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          Container(width: 1, height: 43, color: const Color(0xFFE8C9BA)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hoy',
                  style: TextStyle(
                    color: AdvisorColors.accent,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$sessionCount sesiones · próxima en $nextSessionIn',
                  style: const TextStyle(
                    color: AdvisorColors.secondary,
                    fontSize: 12,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyRequestCard extends StatelessWidget {
  const _EmptyRequestCard();

  @override
  Widget build(BuildContext context) {
    return AdvisorSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, color: Colors.brown.shade200, size: 28),
            const SizedBox(height: 8),
            const Text(
              'No new requests right now.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AdvisorColors.secondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingSessionCard extends StatelessWidget {
  const _UpcomingSessionCard({
    required this.clientName,
    required this.schedule,
  });

  final String clientName;
  final String schedule;

  @override
  Widget build(BuildContext context) {
    final session = clientName.startsWith('Mar')
        ? AdvisorSession.maria
        : AdvisorSession.andres;
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AdvisorSessionDetailsScreen(session: session),
          ),
        );
      },
      borderRadius: BorderRadius.circular(18),
      child: AdvisorSurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
        child: Row(
          children: [
            AdvisorAvatar(name: clientName, radius: 23),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clientName,
                    style: const TextStyle(
                      color: AdvisorColors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    schedule,
                    style: const TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AdvisorColors.successSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '✓  Confirmed',
                      style: TextStyle(
                        color: AdvisorColors.success,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 1,
              height: 46,
              color: AdvisorColors.border,
              margin: const EdgeInsets.symmetric(horizontal: 12),
            ),
            const Icon(
              Icons.videocam_outlined,
              color: AdvisorColors.accent,
              size: 25,
            ),
          ],
        ),
      ),
    );
  }
}
