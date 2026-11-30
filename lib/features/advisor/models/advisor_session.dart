class AdvisorSession {
  const AdvisorSession({
    required this.clientName,
    required this.title,
    required this.startsAt,
    required this.endsAt,
    required this.description,
    required this.clientNotes,
    this.timeZone = 'Bogotá time',
    this.durationMinutes = 60,
    this.previousSessionCount = 1,
  });

  final String clientName;
  final String title;
  final DateTime startsAt;
  final DateTime endsAt;
  final String description;
  final String clientNotes;
  final String timeZone;
  final int durationMinutes;
  final int previousSessionCount;

  static final maria = AdvisorSession(
    clientName: 'María Ríos',
    title: 'Nutrition follow-up consultation',
    startsAt: DateTime(2026, 11, 30, 10),
    endsAt: DateTime(2026, 11, 30, 11),
    description:
        'Review María’s nutrition plan and discuss progress since the last session.',
    clientNotes:
        'I’d like to talk about keeping my meal plan consistent during travel.',
    durationMinutes: 60,
    previousSessionCount: 1,
  );

  static final andres = AdvisorSession(
    clientName: 'Andrés López',
    title: 'Nutrition follow-up consultation',
    startsAt: DateTime(2026, 11, 30, 12),
    endsAt: DateTime(2026, 11, 30, 12, 45),
    description:
        'Review the client’s progress and agree on the next steps for the plan.',
    clientNotes:
        'I want to review my progress and ask a few follow-up questions.',
    durationMinutes: 45,
    previousSessionCount: 2,
  );
}
