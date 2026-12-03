import 'package:flutter/material.dart';

import '../data/advisor_booking_demo_store.dart';
import '../models/advisor_booking_request.dart';
import '../widgets/advisor_booking_request_card.dart';
import '../widgets/advisor_ui_components.dart';
import 'advisor_agenda_screen.dart';
import 'advisor_propose_time_screen.dart';

class AdvisorBookingRequestsScreen extends StatefulWidget {
  const AdvisorBookingRequestsScreen({super.key});

  @override
  State<AdvisorBookingRequestsScreen> createState() =>
      _AdvisorBookingRequestsScreenState();
}

class _AdvisorBookingRequestsScreenState
    extends State<AdvisorBookingRequestsScreen> {
  final List<AdvisorBookingRequest> _requests = [
    AdvisorBookingRequest.laura,
    AdvisorBookingRequest.sofia,
    AdvisorBookingRequest.diego,
  ];
  bool _showReviewed = false;

  List<AdvisorBookingRequest> get _visibleRequests =>
      _requests.where((request) {
        final status = AdvisorBookingDemoStore.statusFor(request);
        return _showReviewed ? status != 'pending' : status == 'pending';
      }).toList();

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _proposeTime(AdvisorBookingRequest request) async {
    final sent = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AdvisorProposeTimeScreen(request: request),
      ),
    );
    if (sent != true || !mounted) return;
    setState(() => AdvisorBookingDemoStore.updateStatus(request, 'proposal'));
    _notify('Time proposal sent. Waiting for client confirmation.');
  }

  void _setStatus(AdvisorBookingRequest request, String status) {
    setState(() => AdvisorBookingDemoStore.updateStatus(request, status));
    _notify(status == 'accepted' ? 'Request accepted.' : 'Request declined.');
  }

  void _acceptRequest(AdvisorBookingRequest request) {
    final session = AdvisorBookingDemoStore.accept(request);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AdvisorAgendaScreen(highlightedSession: session),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _requests
        .where((request) => AdvisorBookingDemoStore.statusFor(request) == 'pending')
        .length;
    final visibleRequests = _visibleRequests;

    return Scaffold(
      backgroundColor: AdvisorColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _RequestsHeader(onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
                children: [
                  _RequestsTabs(
                    showReviewed: _showReviewed,
                    pendingCount: pendingCount,
                    onChanged: (value) => setState(() => _showReviewed = value),
                  ),
                  const SizedBox(height: 13),
                  Text(
                    _showReviewed
                        ? 'Requests you have already reviewed.'
                        : 'Review the requested time before confirming.',
                    style: const TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (visibleRequests.isEmpty)
                    _EmptyRequests(reviewed: _showReviewed)
                  else
                    ...visibleRequests.map((request) {
                      final status = AdvisorBookingDemoStore.statusFor(request);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: status == 'pending'
                            ? AdvisorBookingRequestCard(
                                request: request,
                                onAccept: () => _acceptRequest(request),
                                onProposeTime: () => _proposeTime(request),
                                onDecline: () =>
                                    _setStatus(request, 'declined'),
                              )
                            : _ReviewedRequestCard(
                                request: request,
                                status: status,
                              ),
                      );
                    }),
                ],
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
              Navigator.pushReplacementNamed(context, '/advisor/home');
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/advisor/agenda');
              break;
            case 2:
              Navigator.pushNamed(context, '/advisor/clients');
              break;
            case 3:
              Navigator.pushNamed(context, '/advisor/account');
              break;
            case 4:
              Navigator.pushNamed(context, '/advisor/chats');
              break;
          }
        },
      ),
    );
  }
}

class _RequestsHeader extends StatelessWidget {
  const _RequestsHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: AdvisorColors.ink),
          ),
          const Expanded(
            child: Text(
              'Booking requests',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AdvisorColors.ink,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _RequestsTabs extends StatelessWidget {
  const _RequestsTabs({
    required this.showReviewed,
    required this.pendingCount,
    required this.onChanged,
  });

  final bool showReviewed;
  final int pendingCount;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F0ED),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AdvisorColors.border),
      ),
      child: Row(
        children: [
          _TabOption(
            label: 'Pending $pendingCount',
            selected: !showReviewed,
            onTap: () => onChanged(false),
          ),
          _TabOption(
            label: 'Reviewed',
            selected: showReviewed,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _TabOption extends StatelessWidget {
  const _TabOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AdvisorColors.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : AdvisorColors.ink,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _ReviewedRequestCard extends StatelessWidget {
  const _ReviewedRequestCard({required this.request, required this.status});

  final AdvisorBookingRequest request;
  final String status;

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      'accepted' => 'Accepted',
      'declined' => 'Declined',
      'proposal' => 'Proposal sent · awaiting client',
      _ => 'Reviewed',
    };
    final color = status == 'accepted'
        ? AdvisorColors.success
        : AdvisorColors.accent;
    return AdvisorSurfaceCard(
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          AdvisorAvatar(name: request.clientName, radius: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.clientName,
                  style: const TextStyle(
                    color: AdvisorColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  request.topic,
                  style: const TextStyle(
                    color: AdvisorColors.secondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (status == 'accepted')
            const Icon(Icons.check_circle, color: AdvisorColors.success),
        ],
      ),
    );
  }
}

class _EmptyRequests extends StatelessWidget {
  const _EmptyRequests({required this.reviewed});

  final bool reviewed;

  @override
  Widget build(BuildContext context) {
    return AdvisorSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      child: Column(
        children: [
          Icon(
            reviewed ? Icons.task_alt_outlined : Icons.inbox_outlined,
            size: 32,
            color: AdvisorColors.secondary,
          ),
          const SizedBox(height: 9),
          Text(
            reviewed ? 'No reviewed requests yet.' : 'No pending requests.',
            style: const TextStyle(
              color: AdvisorColors.secondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
