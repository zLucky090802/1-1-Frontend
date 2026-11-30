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

  static List<AdvisorFollowUpTask> samples({String clientName = 'María Ríos'}) {
    final tasks = [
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

    if (clientName.startsWith('And')) {
      tasks[0]
        ..title = 'Preparar preguntas para la próxima lectura'
        ..description = 'Anota los temas que quieres conversar en sesión.'
        ..steps = ['Anotar preguntas', 'Priorizar temas', 'Compartir intención']
        ..resources = const [
          AdvisorTaskResource(
            name: 'Guía de reflexión.pdf',
            kind: AdvisorResourceKind.file,
          ),
        ];
      tasks[1]
        ..title = 'Registrar observaciones de la semana'
        ..description = 'Guarda los eventos que quieras revisar en la lectura.';
      tasks[2].title = 'Escribir reflexión diaria';
      tasks[3].title = 'Definir intención del mes';
      tasks[4].title = 'Revisar calendario de sesiones';
    } else if (clientName.startsWith('Sof')) {
      tasks[0]
        ..title = 'Investigar dos opciones laborales'
        ..description = 'Compara roles que se alineen con tus objetivos.'
        ..steps = ['Buscar opciones', 'Anotar requisitos', 'Elegir una opción']
        ..resources = const [
          AdvisorTaskResource(
            name: 'Plantilla de búsqueda.pdf',
            kind: AdvisorResourceKind.file,
          ),
        ];
      tasks[1]
        ..title = 'Actualizar lista de habilidades'
        ..description = 'Registra habilidades y ejemplos de tu experiencia.';
      tasks[2].title = 'Preparar presentación personal';
      tasks[3].title = 'Definir objetivo profesional';
      tasks[4].title = 'Redactar plan de búsqueda';
    }

    return tasks;
  }
}
