enum AdvisorTaskStatus { draft, active, completed }

class AdvisorTaskResource {
  const AdvisorTaskResource({required this.name, required this.kind});

  final String name;
  final AdvisorResourceKind kind;
}

enum AdvisorResourceKind { file, video }

class AdvisorFollowUpTask {
  AdvisorFollowUpTask({
    required this.id,
    required this.title,
    required this.description,
    required this.steps,
    required this.dueDate,
    required this.status,
    this.resources = const [],
    this.completedSteps = 0,
  });

  final String id;
  String title;
  String description;
  List<String> steps;
  DateTime dueDate;
  AdvisorTaskStatus status;
  List<AdvisorTaskResource> resources;
  int completedSteps;

  static List<AdvisorFollowUpTask> samples() => [
    AdvisorFollowUpTask(
      id: 'habits',
      title: 'Registrar hábitos de la semana',
      description: 'Anota tus comidas y energía al final de cada día.',
      steps: [
        'Registrar comidas',
        'Anotar nivel de energía',
        'Compartir reflexión',
      ],
      dueDate: DateTime(2026, 12, 18),
      status: AdvisorTaskStatus.active,
      resources: const [
        AdvisorTaskResource(
          name: 'Guía hábitos.pdf',
          kind: AdvisorResourceKind.file,
        ),
      ],
      completedSteps: 2,
    ),
    AdvisorFollowUpTask(
      id: 'breathing',
      title: 'Ver video de respiración',
      description: 'Practica la respiración guiada una vez al día.',
      steps: ['Ver el video'],
      dueDate: DateTime(2026, 12, 20),
      status: AdvisorTaskStatus.active,
      resources: const [
        AdvisorTaskResource(
          name: 'Video · 8 min',
          kind: AdvisorResourceKind.video,
        ),
      ],
    ),
    AdvisorFollowUpTask(
      id: 'reflection',
      title: 'Escribir reflexión diaria',
      description: 'Registra cómo te sentiste después de cada práctica.',
      steps: [],
      dueDate: DateTime(2026, 12, 22),
      status: AdvisorTaskStatus.active,
    ),
    AdvisorFollowUpTask(
      id: 'goal',
      title: 'Definir objetivo personal',
      description: 'Elige un objetivo concreto para este mes.',
      steps: ['Elegir objetivo'],
      dueDate: DateTime(2026, 12, 1),
      status: AdvisorTaskStatus.completed,
      completedSteps: 1,
    ),
    AdvisorFollowUpTask(
      id: 'draft',
      title: 'Preparar rutina de la mañana',
      description: '',
      steps: [],
      dueDate: DateTime(2026, 12, 28),
      status: AdvisorTaskStatus.draft,
    ),
  ];
}
