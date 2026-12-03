import 'package:flutter/foundation.dart';

import '../models/advisor_booking_request.dart';
import '../models/advisor_session.dart';

/// Shared in-memory state so the advisor demo can show request decisions
/// consistently across Home, Requests, and Agenda before backend integration.
class AdvisorBookingDemoStore {
  AdvisorBookingDemoStore._();

  static final Map<String, String> _statuses = {};
  static final Map<String, AdvisorSession> _acceptedSessions = {};
  static final ValueNotifier<int> revision = ValueNotifier(0);

  static String statusFor(AdvisorBookingRequest request) =>
      _statuses[request.id] ?? 'pending';

  static List<AdvisorSession> get acceptedSessions =>
      List.unmodifiable(_acceptedSessions.values);

  static AdvisorSession accept(AdvisorBookingRequest request) {
    _statuses[request.id] = 'accepted';
    final session = _acceptedSessions.putIfAbsent(
      request.id,
      () => AdvisorSession(
        clientName: request.clientName,
        title: request.topic,
        startsAt: request.requestedAt,
        endsAt: request.requestedAt.add(
          Duration(minutes: request.durationMinutes),
        ),
        description: request.note,
        clientNotes: request.note,
        timeZone: 'America/Bogota (UTC−5)',
        durationMinutes: request.durationMinutes,
        previousSessionCount: 0,
      ),
    );
    revision.value++;
    return session;
  }

  static void updateStatus(AdvisorBookingRequest request, String status) {
    _statuses[request.id] = status;
    revision.value++;
  }
}
