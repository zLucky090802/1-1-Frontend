import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../advisor/models/advisor_client.dart';
import '../../progress/data/client_progress_demo_store.dart';
import '../../progress/models/client_progress_indicator.dart';
import '../../progress/screens/progress_indicator_details_screen.dart';

class ClientProgressScreen extends StatefulWidget {
  const ClientProgressScreen({super.key});

  @override
  State<ClientProgressScreen> createState() => _ClientProgressScreenState();
}

class _ClientProgressScreenState extends State<ClientProgressScreen> {
  static final _client = AdvisorClient.daniel;

  List<ClientProgressIndicator> get _indicators =>
      ClientProgressDemoStore.forClient(_client.id);

  Future<void> _openFullIndicator(ClientProgressIndicator indicator) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ProgressIndicatorDetailsScreen(
          indicator: indicator,
          isAdvisor: false,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.homeBackground,
    appBar: AppBar(
      backgroundColor: AppColors.homeBackground,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      title: const Text('Mi progreso', style: TextStyle(fontWeight: FontWeight.w700)),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
      children: [
        Row(
          children: [
            const CircleAvatar(
              backgroundColor: AppColors.avatarPlaceholder,
              child: Icon(Icons.person_outline, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _client.name,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  Text(
                    'Asesoría de ${_client.profession.toLowerCase()}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 21),
        const Text(
          'Indicadores de progreso',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Registra tus avances para revisarlos con tu asesor.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 14),
        if (_indicators.isEmpty)
          _EmptyProgressCard()
        else
          ..._indicators.map(
            (indicator) => _ClientIndicatorCard(
              indicator: indicator,
              onTap: () => _openFullIndicator(indicator),
            ),
          ),
        const SizedBox(height: 12),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lock_outline, size: 16, color: AppColors.textSecondary),
            SizedBox(width: 7),
            Expanded(
              child: Text(
                'Estos datos solo son visibles para ti y tu asesor.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _ClientIndicatorCard extends StatelessWidget {
  const _ClientIndicatorCard({required this.indicator, required this.onTap});
  final ClientProgressIndicator indicator;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 11),
    color: Colors.white,
    elevation: 1,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    indicator.name,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
                _KindBadge(label: indicator.kind.label),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              indicator.currentDisplay,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.primaryButton),
            ),
            const SizedBox(height: 3),
            Text(
              '${indicator.kind == ProgressIndicatorKind.milestone ? 'Avance' : 'Inicial: ${indicator.initialDisplay}'}${indicator.targetValue == null ? '' : ' · Meta: ${indicator.formatValue(indicator.targetValue)}'}',
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: indicator.normalizedProgress,
                minHeight: 6,
                color: AppColors.accentPink,
                backgroundColor: const Color(0xFFF4E5DD),
              ),
            ),
            const SizedBox(height: 9),
            if (indicator.clientCanUpdate)
              Row(
                children: [
                  const Icon(Icons.edit_calendar_outlined, size: 15, color: AppColors.accentPink),
                  const SizedBox(width: 5),
                  Text(
                    indicator.latestEntry == null
                        ? 'Toca para registrar tu primer avance'
                        : 'Último registro: ${_dateLabel(indicator.latestEntry!.recordedAt)}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              )
            else
              const Text(
                'El asesor registra este indicador',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
          ],
        ),
      ),
    ),
  );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.indicator});
  final ClientProgressIndicator indicator;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Inicial · ${indicator.initialDisplay}'),
        const SizedBox(height: 4),
        Text('Actual · ${indicator.currentDisplay}', style: const TextStyle(fontWeight: FontWeight.w700)),
        if (indicator.targetValue != null) ...[
          const SizedBox(height: 4),
          Text('Meta · ${indicator.formatValue(indicator.targetValue)}'),
        ],
        const SizedBox(height: 10),
        LinearProgressIndicator(value: indicator.normalizedProgress, color: AppColors.accentPink, backgroundColor: const Color(0xFFF4E5DD)),
      ],
    ),
  );
}

class _KindBadge extends StatelessWidget {
  const _KindBadge({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(color: const Color(0xFFFFE8DE), borderRadius: BorderRadius.circular(14)),
    child: Text(label, style: const TextStyle(color: AppColors.primaryButton, fontSize: 10, fontWeight: FontWeight.w600)),
  );
}

class _EmptyProgressCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)),
    child: const Column(
      children: [
        Icon(Icons.insights_outlined, size: 34, color: AppColors.accentPink),
        SizedBox(height: 9),
        Text('Tu asesor aún no ha creado indicadores.', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600)),
        SizedBox(height: 4),
        Text('Cuando estén listos, podrás registrar tus avances aquí.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    ),
  );
}

String _entryValue(ClientProgressIndicator indicator, ProgressEntry entry) =>
    indicator.kind == ProgressIndicatorKind.milestone
    ? '${entry.completedMilestones ?? 0} de ${indicator.milestoneTotal} pasos'
    : indicator.formatValue(entry.value);

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';
