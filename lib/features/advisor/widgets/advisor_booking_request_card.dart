import 'package:flutter/material.dart';

import '../models/advisor_booking_request.dart';
import 'advisor_ui_components.dart';

class AdvisorBookingRequestCard extends StatelessWidget {
  const AdvisorBookingRequestCard({
    super.key,
    required this.request,
    required this.onAccept,
    required this.onProposeTime,
    required this.onDecline,
    this.compact = false,
  });

  final AdvisorBookingRequest request;
  final VoidCallback onAccept;
  final VoidCallback onProposeTime;
  final VoidCallback onDecline;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AdvisorSurfaceCard(
      padding: EdgeInsets.all(compact ? 13 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdvisorAvatar(
                name: request.clientName,
                radius: compact ? 23 : 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.clientName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AdvisorColors.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      request.topic,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
          const SizedBox(height: 12),
          _RequestInfoRow(
            icon: Icons.calendar_month_outlined,
            text: _dateTimeLabel(request.requestedAt),
          ),
          const SizedBox(height: 6),
          _RequestInfoRow(
            icon: Icons.hourglass_bottom_rounded,
            text: '${request.durationMinutes} min · Video call',
          ),
          if (!compact) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AdvisorColors.accentSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 17,
                    color: AdvisorColors.accent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      request.note,
                      style: const TextStyle(
                        color: AdvisorColors.ink,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              _RequestActionButton(
                label: 'Accept',
                primary: true,
                onPressed: onAccept,
              ),
              _RequestActionButton(
                label: compact ? 'Propose time' : 'Propose another time',
                primary: false,
                onPressed: onProposeTime,
              ),
              _RequestActionButton(
                label: 'Decline',
                primary: false,
                onPressed: onDecline,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RequestInfoRow extends StatelessWidget {
  const _RequestInfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AdvisorColors.accent),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AdvisorColors.ink,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _RequestActionButton extends StatelessWidget {
  const _RequestActionButton({
    required this.label,
    required this.primary,
    required this.onPressed,
  });

  final String label;
  final bool primary;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: primary ? AdvisorColors.accent : Colors.white,
          foregroundColor: primary ? Colors.white : AdvisorColors.accent,
          side: BorderSide(
            color: primary ? AdvisorColors.accent : const Color(0xFFE4B29F),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
          textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
        child: Text(label),
      ),
    );
  }
}

String _dateTimeLabel(DateTime date) {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute == 0
      ? ''
      : ':${date.minute.toString().padLeft(2, '0')}';
  final period = date.hour < 12 ? 'AM' : 'PM';
  return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day} · $hour$minute $period · Bogotá time';
}
