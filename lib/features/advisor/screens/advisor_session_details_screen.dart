import 'package:flutter/material.dart';

import '../../chat/screen/chat_room_screen.dart';
import '../models/advisor_client.dart';
import '../models/advisor_session.dart';
import '../widgets/advisor_ui_components.dart';
import 'advisor_client_details_screen.dart';

class AdvisorSessionDetailsScreen extends StatefulWidget {
  const AdvisorSessionDetailsScreen({super.key, required this.session});

  final AdvisorSession session;

  @override
  State<AdvisorSessionDetailsScreen> createState() =>
      _AdvisorSessionDetailsScreenState();
}

class _AdvisorSessionDetailsScreenState
    extends State<AdvisorSessionDetailsScreen> {
  late AdvisorSessionStatus _status;
  late DateTime _startsAt;
  late DateTime _endsAt;
  String? _cancellationNote;
  final _privateNotes = TextEditingController();
  final _absenceNote = TextEditingController();

  AdvisorSession get session => widget.session;

  @override
  void initState() {
    super.initState();
    _status = session.status;
    _startsAt = session.startsAt;
    _endsAt = session.endsAt;
    _privateNotes.text = session.privateNotes ?? '';
  }

  @override
  void dispose() {
    _privateNotes.dispose();
    _absenceNote.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final client = AdvisorClient.fromSessionName(session.clientName);
    final status = _statusPresentation(_status);
    return Scaffold(
      backgroundColor: AdvisorColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            _Header(onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
                children: [
                  Center(child: _StatusBadge(label: status.$1, color: status.$2, background: status.$3)),
                  const SizedBox(height: 16),
                  Center(child: AdvisorAvatar(name: session.clientName, radius: 42)),
                  const SizedBox(height: 10),
                  Text(session.clientName, textAlign: TextAlign.center, style: const TextStyle(color: AdvisorColors.ink, fontSize: 22, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(session.title, textAlign: TextAlign.center, style: const TextStyle(color: AdvisorColors.secondary, fontSize: 14)),
                  const SizedBox(height: 16),
                  _MetadataCard(session: session, startsAt: _startsAt, endsAt: _endsAt),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatRoomScreen(clientName: session.clientName, clientSpecialty: client?.profession ?? 'Client'))),
                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                    label: const Text('Message client'),
                    style: OutlinedButton.styleFrom(foregroundColor: AdvisorColors.accent, side: const BorderSide(color: AdvisorColors.accent), minimumSize: const Size.fromHeight(46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  ),
                  const SizedBox(height: 19),
                  const _SectionTitle('Session details'),
                  const SizedBox(height: 7),
                  Text(session.description, style: const TextStyle(color: AdvisorColors.secondary, fontSize: 13, height: 1.5)),
                  if (_status == AdvisorSessionStatus.upcoming) ...[
                    const SizedBox(height: 17),
                    _InfoCard(icon: Icons.sticky_note_2_outlined, title: 'Client notes', message: session.clientNotes),
                  ],
                  if (_status == AdvisorSessionStatus.completed) ...[
                    const SizedBox(height: 17),
                    _SectionTitle('Private notes'),
                    const SizedBox(height: 7),
                    _NotesField(controller: _privateNotes, hint: 'Add a private summary of the session...'),
                    const SizedBox(height: 7),
                    const _HelperLine(icon: Icons.lock_outline, text: 'Only you can see these notes.'),
                    const SizedBox(height: 17),
                    const _InfoCard(icon: Icons.checklist_rounded, title: 'Follow-up shared', message: 'Weekly plan · Shared with the client'),
                    const SizedBox(height: 12),
                    AdvisorPrimaryButton(label: 'Save session summary', onPressed: () => _showSaved('Session summary saved.')),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(onPressed: () => Navigator.pushNamed(context, '/advisor/tasks'), icon: const Icon(Icons.share_outlined), label: const Text('Share follow-up'), style: OutlinedButton.styleFrom(foregroundColor: AdvisorColors.accent, side: const BorderSide(color: AdvisorColors.accent), minimumSize: const Size.fromHeight(46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
                  ],
                  if (_status == AdvisorSessionStatus.cancelled) ...[
                    const SizedBox(height: 17),
                    _InfoCard(icon: Icons.info_outline, title: 'Cancellation details', message: _cancellationNote ?? session.cancellationNote ?? 'Cancelled by the client. The session will not take place.'),
                    const SizedBox(height: 15),
                    OutlinedButton.icon(onPressed: _reschedule, icon: const Icon(Icons.calendar_month_outlined), label: const Text('Book a new session'), style: OutlinedButton.styleFrom(foregroundColor: AdvisorColors.accent, side: const BorderSide(color: AdvisorColors.accent), minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
                  ],
                  if (_status == AdvisorSessionStatus.clientAbsent) ...[
                    const SizedBox(height: 17),
                    _InfoCard(icon: Icons.warning_amber_rounded, title: 'Client did not attend', message: 'The session was scheduled for ${_timeLabel(_startsAt)}. You waited ${session.absenceWaitMinutes} minutes.'),
                    const SizedBox(height: 12),
                    _NotesField(controller: _absenceNote, hint: 'Add a note (optional)...'),
                    const SizedBox(height: 12),
                    AdvisorPrimaryButton(label: 'Save absence record', onPressed: () => _showSaved('Absence record saved.')),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(onPressed: _reschedule, icon: const Icon(Icons.calendar_month_outlined), label: const Text('Offer a new time'), style: OutlinedButton.styleFrom(foregroundColor: AdvisorColors.accent, side: const BorderSide(color: AdvisorColors.accent), minimumSize: const Size.fromHeight(46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
                  ],
                  if (_status == AdvisorSessionStatus.upcoming) ...[
                    const SizedBox(height: 18),
                    AdvisorPrimaryButton(label: 'Join the meeting', onPressed: _showMeetingInfo),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(onPressed: _reschedule, icon: const Icon(Icons.calendar_month_outlined), label: const Text('Reschedule'), style: OutlinedButton.styleFrom(foregroundColor: AdvisorColors.accent, side: const BorderSide(color: AdvisorColors.accent), minimumSize: const Size.fromHeight(46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
                    TextButton(onPressed: _cancelSession, child: const Text('Cancel session', style: TextStyle(color: AdvisorColors.secondary))),
                    TextButton.icon(onPressed: _markAbsent, icon: const Icon(Icons.person_off_outlined, size: 18), label: const Text('Mark client as absent'), style: TextButton.styleFrom(foregroundColor: AdvisorColors.secondary)),
                    const _HelperLine(icon: Icons.info_outline, text: 'The meeting link is not configured yet. Add it when the video provider is selected.'),
                  ],
                  if (client != null) ...[
                    const SizedBox(height: 16),
                    InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdvisorClientDetailsScreen(client: client))), borderRadius: BorderRadius.circular(16), child: AdvisorSurfaceCard(padding: const EdgeInsets.all(14), child: Row(children: [const Icon(Icons.person_search_outlined, color: AdvisorColors.accent), const SizedBox(width: 11), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Client history', style: TextStyle(color: AdvisorColors.ink, fontSize: 14, fontWeight: FontWeight.w700)), Text('${session.previousSessionCount} previous ${session.previousSessionCount == 1 ? 'session' : 'sessions'}', style: const TextStyle(color: AdvisorColors.secondary, fontSize: 12))])), const Icon(Icons.chevron_right, color: AdvisorColors.secondary)]))),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showMeetingInfo() async {
    final closeSession = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: const Text('Meeting link not configured'), content: const Text('The meeting will take place outside the app. When it ends, return here to close the session.'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Got it')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Session ended'))]));
    if (closeSession == true && mounted) setState(() => _status = AdvisorSessionStatus.completed);
  }

  Future<void> _cancelSession() async {
    final note = TextEditingController();
    final confirm = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: const Text('Cancel this session?'), content: TextField(controller: note, maxLines: 3, decoration: const InputDecoration(labelText: 'Reason (optional)', border: OutlineInputBorder())), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep session')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Cancel session'))]));
    if (confirm == true && mounted) {
      setState(() {
        _status = AdvisorSessionStatus.cancelled;
        _cancellationNote = note.text.trim().isEmpty ? null : note.text.trim();
      });
      _showSaved(note.text.trim().isEmpty ? 'Session cancelled.' : 'Session cancelled: ${note.text.trim()}');
    }
    note.dispose();
  }

  Future<void> _markAbsent() async {
    final confirm = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: const Text('Mark client as absent?'), content: const Text('Confirm only if the client did not join and you waited the required time.'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Go back')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirm absence'))]));
    if (confirm == true && mounted) setState(() => _status = AdvisorSessionStatus.clientAbsent);
  }

  Future<void> _reschedule() async {
    final date = await showDatePicker(context: context, initialDate: _startsAt.isAfter(DateTime.now()) ? _startsAt : DateTime.now().add(const Duration(days: 1)), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_startsAt));
    if (time == null || !mounted) return;
    setState(() {
      _startsAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      _endsAt = _startsAt.add(Duration(minutes: session.durationMinutes));
      _status = AdvisorSessionStatus.upcoming;
    });
    _showSaved('Session moved to ${_dateLabel(_startsAt)} at ${_timeLabel(_startsAt)}.');
  }

  void _showSaved(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) => SizedBox(height: 54, child: Row(children: [IconButton(onPressed: onBack, tooltip: 'Back', icon: const Icon(Icons.arrow_back, color: AdvisorColors.ink)), const Expanded(child: Text('Session Details', textAlign: TextAlign.center, style: TextStyle(color: AdvisorColors.ink, fontSize: 17, fontWeight: FontWeight.w700))), const SizedBox(width: 48)]));
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color, required this.background});
  final String label;
  final Color color;
  final Color background;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7), decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(22)), child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)));
}

class _MetadataCard extends StatelessWidget {
  const _MetadataCard({required this.session, required this.startsAt, required this.endsAt});
  final AdvisorSession session;
  final DateTime startsAt;
  final DateTime endsAt;
  @override
  Widget build(BuildContext context) => AdvisorSurfaceCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), child: Column(children: [_MetadataRow(icon: Icons.calendar_month_outlined, label: _dateLabel(startsAt)), _MetadataRow(icon: Icons.access_time, label: '${_timeLabel(startsAt)} – ${_timeLabel(endsAt)} · America/Bogota (UTC−5)'), _MetadataRow(icon: Icons.hourglass_bottom_rounded, label: '${session.durationMinutes} min'), const _MetadataRow(icon: Icons.videocam_outlined, label: 'Video call', last: true)]));
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({required this.icon, required this.label, this.last = false});
  final IconData icon;
  final String label;
  final bool last;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(vertical: 9), decoration: last ? null : const BoxDecoration(border: Border(bottom: BorderSide(color: AdvisorColors.border))), child: Row(children: [Icon(icon, size: 19, color: AdvisorColors.accent), const SizedBox(width: 11), Expanded(child: Text(label, style: const TextStyle(color: AdvisorColors.ink, fontSize: 12)))]));
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Text(title, style: const TextStyle(color: AdvisorColors.ink, fontSize: 16, fontWeight: FontWeight.w700));
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => AdvisorSurfaceCard(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Icon(icon, color: AdvisorColors.accent, size: 19), const SizedBox(width: 8), Text(title, style: const TextStyle(color: AdvisorColors.ink, fontWeight: FontWeight.w700))]), const SizedBox(height: 7), Text(message, style: const TextStyle(color: AdvisorColors.secondary, fontSize: 13, height: 1.45))]));
}

class _NotesField extends StatelessWidget {
  const _NotesField({required this.controller, required this.hint});
  final TextEditingController controller;
  final String hint;
  @override
  Widget build(BuildContext context) => TextField(controller: controller, maxLines: 4, decoration: InputDecoration(hintText: hint, filled: true, fillColor: Colors.white, contentPadding: const EdgeInsets.all(14), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AdvisorColors.border)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AdvisorColors.border))));
}

class _HelperLine extends StatelessWidget {
  const _HelperLine({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, size: 15, color: AdvisorColors.secondary), const SizedBox(width: 6), Expanded(child: Text(text, style: const TextStyle(color: AdvisorColors.secondary, fontSize: 11)))]);
}

(String, Color, Color) _statusPresentation(AdvisorSessionStatus status) => switch (status) {
  AdvisorSessionStatus.upcoming => ('Upcoming', AdvisorColors.accent, AdvisorColors.accentSoft),
  AdvisorSessionStatus.completed => ('Completed', AdvisorColors.success, AdvisorColors.successSoft),
  AdvisorSessionStatus.cancelled => ('Cancelled', AdvisorColors.secondary, Color(0xFFF0ECEA)),
  AdvisorSessionStatus.clientAbsent => ('Client absent', Color(0xFF9B5B12), Color(0xFFFFF0D7)),
};

String _dateLabel(DateTime date) {
  const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}, ${date.year}';
}

String _timeLabel(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute == 0 ? '' : ':${date.minute.toString().padLeft(2, '0')}';
  return '$hour$minute ${date.hour < 12 ? 'AM' : 'PM'}';
}
