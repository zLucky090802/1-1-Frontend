import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

enum _ClientSessionState { upcoming, cancelled, rescheduleRequested }

class SessionDetailsPage extends StatefulWidget {
  const SessionDetailsPage({
    super.key,
    this.advisorName = 'Maria Rios - Nutritional Coach',
    this.sessionTitle = 'Healthy & Nutrition consultation',
    this.dateLabel = 'Wednesday, December 2 · 10:00 AM',
    this.imageUrl,
  });

  final String advisorName;
  final String sessionTitle;
  final String dateLabel;
  final String? imageUrl;

  @override
  State<SessionDetailsPage> createState() => _SessionDetailsPageState();
}

class _SessionDetailsPageState extends State<SessionDetailsPage> {
  final TextEditingController _notesController = TextEditingController();
  _ClientSessionState _state = _ClientSessionState.upcoming;
  String? _requestedTime;
  String? _requestNote;
  String? _cancellationReason;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUpcoming = _state == _ClientSessionState.upcoming;
    return Scaffold(
      backgroundColor: AppColors.homeBackground,
      body: SafeArea(
        child: Column(
          children: [
            _ClientSessionHeader(onBack: () => Navigator.maybePop(context)),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 13, 22, 24),
                children: [
                  Center(child: _ClientStatusBadge(state: _state)),
                  const SizedBox(height: 20),
                  Center(
                    child: CircleAvatar(
                      radius: 48,
                      backgroundColor: AppColors.avatarPlaceholder,
                      foregroundImage: widget.imageUrl == null
                          ? null
                          : NetworkImage(widget.imageUrl!),
                      child: widget.imageUrl == null
                          ? const Icon(Icons.person, color: Colors.white, size: 45)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(widget.sessionTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 5),
                  Text('with ${widget.advisorName}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                  const SizedBox(height: 20),
                  _ClientSessionInfoCard(dateLabel: widget.dateLabel),
                  const SizedBox(height: 22),
                  const _ClientSectionTitle('Description'),
                  const SizedBox(height: 7),
                  const Text('Follow-up session to review progress and agree on the next steps.', style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5)),
                  const SizedBox(height: 22),
                  const _ClientSectionTitle('Notes for your advisor'),
                  const SizedBox(height: 9),
                  TextField(
                    controller: _notesController,
                    maxLines: 4,
                    enabled: isUpcoming,
                    decoration: InputDecoration(
                      hintText: 'Add questions or context before the session...',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(15),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.inputBorder)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.inputBorder)),
                    ),
                  ),
                  if (_state == _ClientSessionState.rescheduleRequested) ...[
                    const SizedBox(height: 17),
                    _ClientInfoCard(icon: Icons.hourglass_top_rounded, title: 'Reschedule requested', message: 'Your current session remains booked until the advisor confirms a new time.\n\nPreferred time: ${_requestedTime ?? 'Not selected'}${_requestNote == null ? '' : '\nNote: $_requestNote'}'),
                  ],
                  if (_state == _ClientSessionState.cancelled) ...[
                    const SizedBox(height: 17),
                    _ClientInfoCard(icon: Icons.event_busy_outlined, title: 'Session cancelled', message: _cancellationReason == null ? 'This session is no longer scheduled.' : 'Reason: $_cancellationReason'),
                  ],
                ],
              ),
            ),
            if (isUpcoming)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentPink, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                        onPressed: () => _showMeetingNotice(context),
                        child: const Text('Join the meeting', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextButton.icon(
                      onPressed: _requestReschedule,
                      icon: const Icon(Icons.calendar_month_outlined, size: 18),
                      label: const Text('Request a different time'),
                      style: TextButton.styleFrom(foregroundColor: AppColors.primaryButton, minimumSize: const Size.fromHeight(42)),
                    ),
                    TextButton(
                      onPressed: _cancelSession,
                      child: const Text('Cancel session', style: TextStyle(color: AppColors.textSecondary)),
                    ),
                    const Text('Times shown in America/Bogota (UTC−5)', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _cancelSession() async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel this session?'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text('This will cancel your session with ${widget.advisorName}.'), const SizedBox(height: 12), TextField(controller: reasonController, maxLines: 2, decoration: const InputDecoration(labelText: 'Reason (optional)', border: OutlineInputBorder()))]),
        actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep session')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirm cancellation'))],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() {
        _state = _ClientSessionState.cancelled;
        _cancellationReason = reasonController.text.trim().isEmpty ? null : reasonController.text.trim();
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Session cancelled.')));
    }
    reasonController.dispose();
  }

  Future<void> _requestReschedule() async {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final date = await showDatePicker(context: context, initialDate: tomorrow, firstDate: tomorrow, lastDate: DateTime.now().add(const Duration(days: 180)));
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 10, minute: 0));
    if (time == null || !mounted) return;
    final noteController = TextEditingController();
    final submit = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: const Text('Send reschedule request?'), content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Preferred time: ${_formatDate(date)} · ${time.format(context)}'), const SizedBox(height: 12), TextField(controller: noteController, maxLines: 2, decoration: const InputDecoration(labelText: 'Note for your advisor (optional)', border: OutlineInputBorder()))]), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Go back')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Send request'))]));
    if (submit == true && mounted) {
      setState(() {
        _state = _ClientSessionState.rescheduleRequested;
        _requestedTime = '${_formatDate(date)} · ${time.format(context)}';
        _requestNote = noteController.text.trim().isEmpty ? null : noteController.text.trim();
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reschedule request sent to your advisor.')));
    }
    noteController.dispose();
  }

  void _showMeetingNotice(BuildContext context) {
    showDialog<void>(context: context, builder: (context) => AlertDialog(title: const Text('Meeting link not available'), content: const Text('The meeting will take place outside the app. Ask your advisor for the meeting link.'), actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Got it'))]));
  }
}

class _ClientSessionHeader extends StatelessWidget {
  const _ClientSessionHeader({required this.onBack});
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0), child: Row(children: [IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary)), const Expanded(child: Text('Session details', textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary))), const SizedBox(width: 48)]));
}

class _ClientStatusBadge extends StatelessWidget {
  const _ClientStatusBadge({required this.state});
  final _ClientSessionState state;
  @override
  Widget build(BuildContext context) {
    final (label, color, background) = switch (state) {
      _ClientSessionState.upcoming => ('Upcoming', AppColors.primaryButton, const Color(0xFFFFE8DE)),
      _ClientSessionState.cancelled => ('Cancelled', AppColors.textSecondary, const Color(0xFFEDEAE7)),
      _ClientSessionState.rescheduleRequested => ('Reschedule requested', const Color(0xFF9B5B12), const Color(0xFFFFF0D7)),
    };
    return Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7), decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)), child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)));
  }
}

class _ClientSessionInfoCard extends StatelessWidget {
  const _ClientSessionInfoCard({required this.dateLabel});
  final String dateLabel;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4))]), child: Column(children: [_infoRow(Icons.calendar_month_outlined, dateLabel), const Divider(height: 20), _infoRow(Icons.access_time, '45 min · America/Bogota (UTC−5)'), const Divider(height: 20), _infoRow(Icons.videocam_outlined, 'Video call')]));
  Widget _infoRow(IconData icon, String text) => Row(children: [Icon(icon, size: 18, color: AppColors.accentPink), const SizedBox(width: 10), Expanded(child: Text(text, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)))]);
}

class _ClientSectionTitle extends StatelessWidget {
  const _ClientSectionTitle(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700));
}

class _ClientInfoCard extends StatelessWidget {
  const _ClientInfoCard({required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: const Color(0xFFFFF0D7), borderRadius: BorderRadius.circular(15)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: const Color(0xFF9B5B12)), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)), const SizedBox(height: 5), Text(message, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4))]))]));
}

String _formatDate(DateTime date) {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
}
