class AdvisorBookingRequest {
  const AdvisorBookingRequest({
    required this.id,
    required this.clientName,
    required this.topic,
    required this.requestedAt,
    required this.durationMinutes,
    required this.note,
  });

  final String id;
  final String clientName;
  final String topic;
  final DateTime requestedAt;
  final int durationMinutes;
  final String note;

  static final laura = AdvisorBookingRequest(
    id: 'request-laura',
    clientName: 'Laura Mendez',
    topic: 'Marketing consultation',
    requestedAt: DateTime(2026, 12, 1, 15),
    durationMinutes: 45,
    note: 'I’d like help planning my launch.',
  );

  static final sofia = AdvisorBookingRequest(
    id: 'request-sofia',
    clientName: 'Sofia Torres',
    topic: 'Career guidance',
    requestedAt: DateTime(2026, 12, 2, 11),
    durationMinutes: 60,
    note: 'I’m preparing for a career change.',
  );

  static final diego = AdvisorBookingRequest(
    id: 'request-diego',
    clientName: 'Diego Ramirez',
    topic: 'Cloud architecture',
    requestedAt: DateTime(2026, 12, 3, 9, 30),
    durationMinutes: 45,
    note: 'I need a review of my current setup.',
  );
}
