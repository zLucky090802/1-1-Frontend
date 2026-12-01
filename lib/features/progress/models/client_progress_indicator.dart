enum ProgressIndicatorKind { number, scale, milestone }

extension ProgressIndicatorKindLabel on ProgressIndicatorKind {
  String get label => switch (this) {
    ProgressIndicatorKind.number => 'Número',
    ProgressIndicatorKind.scale => 'Escala 1–5',
    ProgressIndicatorKind.milestone => 'Hito',
  };
}

class ProgressEntry {
  ProgressEntry({
    required this.recordedAt,
    this.value,
    this.completedMilestones,
    this.note = '',
    this.recordedBy = 'Cliente',
  });

  final DateTime recordedAt;
  final double? value;
  final int? completedMilestones;
  final String note;
  final String recordedBy;
}

class ClientProgressIndicator {
  ClientProgressIndicator({
    required this.id,
    required this.clientId,
    required this.name,
    required this.kind,
    this.unit = '',
    this.initialValue,
    this.targetValue,
    this.milestoneTotal,
    this.clientCanUpdate = true,
    this.advisorCanUpdate = true,
    this.frequency = 'Semanal',
    this.description = '',
    this.isPaused = false,
    this.isArchived = false,
    List<ProgressEntry>? entries,
  }) : entries = entries ?? [];

  final String id;
  final String clientId;
  final String name;
  final ProgressIndicatorKind kind;
  final String unit;
  final double? initialValue;
  final double? targetValue;
  final int? milestoneTotal;
  bool clientCanUpdate;
  bool advisorCanUpdate;
  final String frequency;
  final String description;
  final List<ProgressEntry> entries;
  bool isPaused;
  bool isArchived;

  ProgressEntry? get latestEntry => entries.isEmpty ? null : entries.last;

  double? get latestValue => latestEntry?.value ?? initialValue;

  int get latestMilestones => latestEntry?.completedMilestones ?? 0;

  String formatValue(double? value) {
    if (value == null) return 'Sin registros';
    final text = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1).replaceAll('.', ',');
    if (kind == ProgressIndicatorKind.scale) return '$text / 5';
    return unit.isEmpty ? text : '$text $unit';
  }

  String get currentDisplay => kind == ProgressIndicatorKind.milestone
      ? '$latestMilestones de ${milestoneTotal ?? 0} pasos'
      : formatValue(latestValue);

  String get initialDisplay => kind == ProgressIndicatorKind.milestone
      ? '0 de ${milestoneTotal ?? 0} pasos'
      : formatValue(initialValue);

  double get normalizedProgress {
    if (kind == ProgressIndicatorKind.milestone) {
      final total = milestoneTotal ?? 0;
      return total == 0
          ? 0.0
          : (latestMilestones / total).clamp(0.0, 1.0).toDouble();
    }
    final current = latestValue;
    final initial = initialValue;
    final target = targetValue;
    if (current == null || initial == null || target == null || target == initial) {
      return 0;
    }
    return ((current - initial) / (target - initial))
        .clamp(0.0, 1.0)
        .toDouble();
  }

  bool get goalReached => kind == ProgressIndicatorKind.milestone
      ? milestoneTotal != null && latestMilestones >= milestoneTotal!
      : targetValue != null && normalizedProgress >= 1 && latestValue != null;

  ClientProgressIndicator copyWith({
    String? name,
    String? unit,
    double? initialValue,
    double? targetValue,
    bool clearTarget = false,
    bool? clientCanUpdate,
    bool? advisorCanUpdate,
    String? frequency,
    String? description,
  }) =>
      ClientProgressIndicator(
        id: id,
        clientId: clientId,
        name: name ?? this.name,
        kind: kind,
        unit: unit ?? this.unit,
        initialValue: initialValue ?? this.initialValue,
        targetValue: clearTarget ? null : targetValue ?? this.targetValue,
        milestoneTotal: milestoneTotal,
        clientCanUpdate: clientCanUpdate ?? this.clientCanUpdate,
        advisorCanUpdate: advisorCanUpdate ?? this.advisorCanUpdate,
        frequency: frequency ?? this.frequency,
        description: description ?? this.description,
        isPaused: isPaused,
        isArchived: isArchived,
        entries: List.of(entries),
      );

  void addEntry(ProgressEntry entry) {
    entries.add(entry);
    entries.sort((first, second) => first.recordedAt.compareTo(second.recordedAt));
  }
}
