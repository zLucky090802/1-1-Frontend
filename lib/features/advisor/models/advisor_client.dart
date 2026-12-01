class AdvisorClient {
  const AdvisorClient({
    required this.id,
    required this.name,
    required this.profession,
    required this.lastActivity,
    required this.chatPreview,
    required this.unreadCount,
    required this.isActive,
    required this.nextSessionLabel,
    required this.nextSessionAt,
    required this.timeZone,
    required this.planTitle,
    required this.completedTasks,
    required this.totalTasks,
    required this.history,
  });

  final String id;
  final String name;
  final String profession;
  final String lastActivity;
  final String chatPreview;
  final int unreadCount;
  final bool isActive;
  final String nextSessionLabel;
  final DateTime? nextSessionAt;
  final String timeZone;
  final String planTitle;
  final int completedTasks;
  final int totalTasks;
  final List<AdvisorClientSession> history;

  static final maria = AdvisorClient(
    id: 'maria',
    name: 'María Ríos',
    profession: 'Coaching personal',
    lastActivity: 'Última sesión · 12 nov',
    chatPreview: 'Esta semana avancé con los ejercicios.',
    unreadCount: 0,
    isActive: true,
    nextSessionLabel: '18 dic · 10:00 a. m.',
    nextSessionAt: DateTime(2026, 12, 18, 10),
    timeZone: 'Bogotá (GMT−5)',
    planTitle: 'Plan de bienestar',
    completedTasks: 3,
    totalTasks: 5,
    history: [
      AdvisorClientSession(
        title: 'Sesión de seguimiento',
        dateLabel: '12 nov · Completada',
        completed: true,
      ),
      AdvisorClientSession(
        title: 'Primera asesoría',
        dateLabel: '4 nov · Completada',
        completed: true,
      ),
      AdvisorClientSession(
        title: 'Próxima sesión',
        dateLabel: '18 dic · Programada',
        completed: false,
      ),
    ],
  );

  static final daniel = AdvisorClient(
    id: 'daniel',
    name: 'Daniel Espitia',
    profession: 'Coaching personal',
    lastActivity: 'Última actualización · Hoy',
    chatPreview: 'Esta semana registré un nuevo avance.',
    unreadCount: 0,
    isActive: true,
    nextSessionLabel: 'Próxima sesión por confirmar',
    nextSessionAt: null,
    timeZone: 'Bogotá (UTC−5)',
    planTitle: 'Objetivos personales',
    completedTasks: 2,
    totalTasks: 4,
    history: [
      AdvisorClientSession(
        title: 'Sesión de seguimiento',
        dateLabel: 'Hoy · Completada',
        completed: true,
      ),
    ],
  );

  static final all = <AdvisorClient>[
    daniel,
    maria,
    AdvisorClient(
      id: 'andres',
      name: 'Andrés López',
      profession: 'Astrología',
      lastActivity: 'Última sesión · 10 nov',
      chatPreview: 'Quería preguntarte por la próxima lectura.',
      unreadCount: 1,
      isActive: true,
      nextSessionLabel: '21 dic · 12:00 p. m.',
      nextSessionAt: DateTime(2026, 12, 21, 12),
      timeZone: 'Bogotá (GMT−5)',
      planTitle: 'Ciclo de reflexión',
      completedTasks: 2,
      totalTasks: 4,
      history: [
        AdvisorClientSession(
          title: 'Lectura de seguimiento',
          dateLabel: '10 nov · Completada',
          completed: true,
        ),
        AdvisorClientSession(
          title: 'Próxima lectura',
          dateLabel: '21 dic · Programada',
          completed: false,
        ),
      ],
    ),
    AdvisorClient(
      id: 'carla',
      name: 'Carla Ruiz',
      profession: 'Nutrición',
      lastActivity: 'Próxima sesión · 18 dic',
      chatPreview: 'Gracias por compartir la guía.',
      unreadCount: 0,
      isActive: true,
      nextSessionLabel: '18 dic · 3:00 p. m.',
      nextSessionAt: DateTime(2026, 12, 18, 15),
      timeZone: 'Bogotá (GMT−5)',
      planTitle: 'Hábitos y energía',
      completedTasks: 4,
      totalTasks: 6,
      history: [
        AdvisorClientSession(
          title: 'Revisión de hábitos',
          dateLabel: '4 nov · Completada',
          completed: true,
        ),
        AdvisorClientSession(
          title: 'Próxima sesión',
          dateLabel: '18 dic · Programada',
          completed: false,
        ),
      ],
    ),
    AdvisorClient(
      id: 'sofia',
      name: 'Sofía Torres',
      profession: 'Orientación profesional',
      lastActivity: 'Último mensaje · 9:42 a. m.',
      chatPreview: 'Esta semana avancé con los ejercicios.',
      unreadCount: 2,
      isActive: false,
      nextSessionLabel: 'Sin sesión programada',
      nextSessionAt: null,
      timeZone: 'Bogotá (GMT−5)',
      planTitle: 'Cambio de carrera',
      completedTasks: 1,
      totalTasks: 3,
      history: [
        AdvisorClientSession(
          title: 'Sesión de orientación',
          dateLabel: '2 nov · Completada',
          completed: true,
        ),
      ],
    ),
  ];

  static AdvisorClient? fromSessionName(String name) {
    final normalized = name.toLowerCase();
    for (final client in all) {
      if (normalized.startsWith(client.name.substring(0, 3).toLowerCase())) {
        return client;
      }
    }
    return null;
  }
}

class AdvisorClientSession {
  const AdvisorClientSession({
    required this.title,
    required this.dateLabel,
    required this.completed,
  });

  final String title;
  final String dateLabel;
  final bool completed;
}
