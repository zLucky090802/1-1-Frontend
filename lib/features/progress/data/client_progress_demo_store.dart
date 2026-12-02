import '../models/client_progress_indicator.dart';

class ClientProgressDemoStore {
  ClientProgressDemoStore._();

  static final _indicators = <String, List<ClientProgressIndicator>>{
    'daniel': [
      ClientProgressIndicator(
        id: 'daniel_weight',
        clientId: 'daniel',
        name: 'Peso corporal',
        kind: ProgressIndicatorKind.number,
        unit: 'kg',
        initialValue: 74,
        targetValue: 70,
        frequency: 'Semanal',
        description: 'Registro voluntario de la medición semanal.',
        entries: [
          ProgressEntry(
            recordedAt: DateTime.now().subtract(const Duration(days: 28)),
            value: 74,
            note: 'Inicio del seguimiento',
          ),
          ProgressEntry(
            recordedAt: DateTime.now().subtract(const Duration(days: 14)),
            value: 73.1,
            note: 'Medición de la mañana',
          ),
          ProgressEntry(
            recordedAt: DateTime.now().subtract(const Duration(days: 7)),
            value: 72.8,
            note: 'Medición semanal',
          ),
          ProgressEntry(
            recordedAt: DateTime.now(),
            value: 72.4,
            note: 'Medición de la mañana',
          ),
        ],
      ),
      ClientProgressIndicator(
        id: 'daniel_confidence',
        clientId: 'daniel',
        name: 'Confianza al presentar',
        kind: ProgressIndicatorKind.scale,
        initialValue: 2,
        targetValue: 5,
        frequency: 'Después de cada práctica',
        entries: [
          ProgressEntry(
            recordedAt: DateTime.now().subtract(const Duration(days: 7)),
            value: 3,
            note: 'Práctica guiada',
          ),
          ProgressEntry(
            recordedAt: DateTime.now(),
            value: 4,
            note: 'Presentación a cliente',
          ),
        ],
      ),
    ],
    'maria': [
      ClientProgressIndicator(
        id: 'maria_weight',
        clientId: 'maria',
        name: 'Peso corporal',
        kind: ProgressIndicatorKind.number,
        unit: 'kg',
        initialValue: 74,
        targetValue: 70,
        frequency: 'Semanal',
        description: 'Registro voluntario de la medición semanal.',
        entries: [
          ProgressEntry(
            recordedAt: DateTime.now().subtract(const Duration(days: 28)),
            value: 74,
            note: 'Inicio del seguimiento',
          ),
          ProgressEntry(
            recordedAt: DateTime.now().subtract(const Duration(days: 14)),
            value: 73.1,
            note: 'Medición de la mañana',
          ),
          ProgressEntry(
            recordedAt: DateTime.now().subtract(const Duration(days: 7)),
            value: 72.8,
            note: 'Medición semanal',
          ),
          ProgressEntry(
            recordedAt: DateTime.now(),
            value: 72.4,
            note: 'Medición de la mañana',
          ),
        ],
      ),
      ClientProgressIndicator(
        id: 'maria_confidence',
        clientId: 'maria',
        name: 'Confianza al presentar',
        kind: ProgressIndicatorKind.scale,
        initialValue: 2,
        targetValue: 5,
        frequency: 'Después de cada práctica',
        entries: [
          ProgressEntry(
            recordedAt: DateTime.now().subtract(const Duration(days: 7)),
            value: 3,
            note: 'Práctica guiada',
          ),
          ProgressEntry(
            recordedAt: DateTime.now(),
            value: 4,
            note: 'Presentación a cliente',
          ),
        ],
      ),
    ],
    'andres': [
      ClientProgressIndicator(
        id: 'andres_portfolio',
        clientId: 'andres',
        name: 'Portafolio publicado',
        kind: ProgressIndicatorKind.milestone,
        milestoneTotal: 5,
        frequency: 'Al completar cada paso',
        description: 'Avance en la preparación del portafolio profesional.',
        entries: [
          ProgressEntry(
            recordedAt: DateTime.now().subtract(const Duration(days: 2)),
            completedMilestones: 3,
            note: 'Proyectos seleccionados y perfil actualizado.',
          ),
        ],
      ),
      ClientProgressIndicator(
        id: 'andres_interviews',
        clientId: 'andres',
        name: 'Entrevistas realizadas',
        kind: ProgressIndicatorKind.number,
        unit: 'entrevistas',
        initialValue: 0,
        targetValue: 4,
        frequency: 'Mensual',
        entries: [
          ProgressEntry(
            recordedAt: DateTime.now().subtract(const Duration(days: 1)),
            value: 1,
            note: 'Primera entrevista de práctica.',
          ),
        ],
      ),
    ],
    'carla': [],
    'sofia': [],
  };

  static List<ClientProgressIndicator> forClient(String clientId) =>
      _indicators.putIfAbsent(clientId, () => []);

  static void addIndicator(ClientProgressIndicator indicator) {
    forClient(indicator.clientId).insert(0, indicator);
  }

  static void replaceIndicator(ClientProgressIndicator indicator) {
    final indicators = forClient(indicator.clientId);
    final index = indicators.indexWhere((item) => item.id == indicator.id);
    if (index >= 0) indicators[index] = indicator;
  }
}
