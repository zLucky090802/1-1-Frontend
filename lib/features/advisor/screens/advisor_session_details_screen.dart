import 'package:flutter/material.dart';

import '../../chat/screen/chat_room_screen.dart';
import '../models/advisor_client.dart';
import '../models/advisor_session.dart';
import '../widgets/advisor_ui_components.dart';
import 'advisor_client_details_screen.dart';

class AdvisorSessionDetailsScreen extends StatelessWidget {
  const AdvisorSessionDetailsScreen({super.key, required this.session});

  final AdvisorSession session;

  @override
  Widget build(BuildContext context) {
    final clientRecord = AdvisorClient.fromSessionName(session.clientName);
    return Scaffold(
      backgroundColor: AdvisorColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            _SessionDetailsHeader(
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AdvisorColors.accent),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Upcoming',
                        style: TextStyle(
                          color: AdvisorColors.accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: AdvisorAvatar(name: session.clientName, radius: 48),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    session.clientName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AdvisorColors.ink,
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    session.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AdvisorColors.ink,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _SessionMetadataCard(session: session),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatRoomScreen(
                          clientName: session.clientName,
                          clientSpecialty:
                              clientRecord?.profession ?? 'Advisory client',
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                    label: const Text('Message client'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdvisorColors.accent,
                      side: const BorderSide(color: AdvisorColors.accent),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Session description',
                    style: TextStyle(
                      color: AdvisorColors.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    session.description,
                    style: const TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  AdvisorSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Client’s notes',
                          style: TextStyle(
                            color: AdvisorColors.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          session.clientNotes,
                          style: const TextStyle(
                            color: AdvisorColors.secondary,
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: clientRecord == null
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AdvisorClientDetailsScreen(
                                client: clientRecord,
                              ),
                            ),
                          ),
                    borderRadius: BorderRadius.circular(16),
                    child: AdvisorSurfaceCard(
                      padding: const EdgeInsets.all(14),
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
                              Icons.description_outlined,
                              color: AdvisorColors.ink,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Previous sessions',
                                  style: TextStyle(
                                    color: AdvisorColors.ink,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${session.previousSessionCount} previous ${session.previousSessionCount == 1 ? 'session' : 'sessions'}',
                                  style: const TextStyle(
                                    color: AdvisorColors.secondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: AdvisorColors.secondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: AdvisorPrimaryButton(
                label: 'Join the meeting',
                onPressed: () =>
                    _showMessage(context, 'The video meeting will open here.'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionDetailsHeader extends StatelessWidget {
  const _SessionDetailsHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back, color: AdvisorColors.ink),
          ),
          const Expanded(
            child: Text(
              'Session Details',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AdvisorColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            tooltip: 'More options',
            icon: const Icon(Icons.more_vert, color: AdvisorColors.ink),
          ),
        ],
      ),
    );
  }
}

class _SessionMetadataCard extends StatelessWidget {
  const _SessionMetadataCard({required this.session});

  final AdvisorSession session;

  @override
  Widget build(BuildContext context) {
    final date = session.startsAt;
    return AdvisorSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      child: Column(
        children: [
          _MetadataRow(
            icon: Icons.calendar_month_outlined,
            label: _dateLabel(date),
          ),
          _MetadataRow(
            icon: Icons.access_time,
            label:
                '${_timeLabel(session.startsAt)}–${_timeLabel(session.endsAt)} · ${session.timeZone}',
          ),
          _MetadataRow(
            icon: Icons.hourglass_bottom_rounded,
            label: '${session.durationMinutes} min',
          ),
          const _MetadataRow(
            icon: Icons.videocam_outlined,
            label: 'Video call',
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({
    required this.icon,
    required this.label,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: isLast
          ? null
          : const BoxDecoration(
              border: Border(bottom: BorderSide(color: AdvisorColors.border)),
            ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AdvisorColors.accentSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: AdvisorColors.ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AdvisorColors.ink, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

String _dateLabel(DateTime date) {
  const weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}, ${date.year}';
}

String _timeLabel(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute == 0
      ? ''
      : ':${date.minute.toString().padLeft(2, '0')}';
  return '$hour$minute ${date.hour < 12 ? 'AM' : 'PM'}';
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
