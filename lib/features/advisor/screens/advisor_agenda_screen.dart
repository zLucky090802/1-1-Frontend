import 'package:flutter/material.dart';

import '../data/advisor_booking_demo_store.dart';
import '../models/advisor_session.dart';
import '../widgets/advisor_ui_components.dart';
import 'advisor_session_details_screen.dart';

enum _AgendaView { day, week, month }

class AdvisorAgendaScreen extends StatefulWidget {
  const AdvisorAgendaScreen({super.key, this.highlightedSession});

  final AdvisorSession? highlightedSession;

  @override
  State<AdvisorAgendaScreen> createState() => _AdvisorAgendaScreenState();
}

class _AdvisorAgendaScreenState extends State<AdvisorAgendaScreen> {
  static final DateTime _demoToday = DateUtils.dateOnly(DateTime.now());
  late DateTime _selectedDate;
  _AgendaView _view = _AgendaView.week;

  late final List<AdvisorSession> _sessions = [
    AdvisorSession.maria,
    AdvisorSession.andres,
    ...AdvisorBookingDemoStore.acceptedSessions,
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateUtils.dateOnly(
      widget.highlightedSession?.startsAt ?? _demoToday,
    );
    if (widget.highlightedSession != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Solicitud confirmada y añadida a Agenda.')),
        );
      });
    }
  }

  DateTime get _weekStart =>
      _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));

  List<DateTime> get _weekDates =>
      List.generate(7, (index) => _weekStart.add(Duration(days: index)));

  List<AdvisorSession> get _selectedDaySessions =>
      _sessions
          .where((session) => _isSameDay(session.startsAt, _selectedDate))
          .toList()
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

  void _moveDate(int offset) {
    setState(() {
      if (_view == _AgendaView.month) {
        _selectedDate = DateTime(
          _selectedDate.year,
          _selectedDate.month + offset,
          1,
        );
      } else {
        _selectedDate = _selectedDate.add(
          Duration(days: offset * (_view == _AgendaView.week ? 7 : 1)),
        );
      }
    });
  }

  void _openSession(AdvisorSession session) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdvisorSessionDetailsScreen(session: session),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdvisorColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _AgendaAppBar(
              onBack: () => Navigator.of(context).maybePop(),
              onHours: () => Navigator.pushNamed(context, '/advisor/hours'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                children: [
                  _DateNavigation(
                    label: _dateRangeLabel,
                    onPrevious: () => _moveDate(-1),
                    onNext: () => _moveDate(1),
                    onToday: () => setState(() => _selectedDate = _demoToday),
                  ),
                  const SizedBox(height: 14),
                  _ViewSelector(
                    value: _view,
                    onChanged: (view) => setState(() => _view = view),
                  ),
                  const SizedBox(height: 14),
                  if (_view == _AgendaView.week) ...[
                    _WeekStrip(
                      dates: _weekDates,
                      selectedDate: _selectedDate,
                      onSelected: (date) =>
                          setState(() => _selectedDate = date),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_view == _AgendaView.month) ...[
                    _MonthCalendar(
                      month: _selectedDate,
                      selectedDate: _selectedDate,
                      sessions: _sessions,
                      onSelected: (date) =>
                          setState(() => _selectedDate = date),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _DayTimeline(
                    date: _selectedDate,
                    sessions: _selectedDaySessions,
                    onSessionTap: _openSession,
                  ),
                  const SizedBox(height: 14),
                  const _SessionsLegend(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AdvisorBottomNavigation(
        currentIndex: 1,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/advisor/home');
              break;
            case 1:
              break;
            case 2:
              Navigator.pushNamed(context, '/advisor/chats');
              break;
            case 3:
              Navigator.pushNamed(context, '/advisor/clients');
              break;
            case 4:
              Navigator.pushNamed(context, '/advisor/account');
              break;
          }
        },
      ),
    );
  }

  String get _dateRangeLabel {
    if (_view == _AgendaView.month) {
      return '${_monthName(_selectedDate.month)} ${_selectedDate.year}';
    }
    if (_view == _AgendaView.day) return _longDate(_selectedDate);
    final start = _weekStart;
    final end = start.add(const Duration(days: 6));
    if (start.month == end.month) {
      return '${_monthName(start.month)} ${start.day} – ${end.day}, ${start.year}';
    }
    return '${_shortDate(start)} – ${_shortDate(end)}, ${end.year}';
  }
}

class _AgendaAppBar extends StatelessWidget {
  const _AgendaAppBar({required this.onBack, required this.onHours});

  final VoidCallback onBack;
  final VoidCallback onHours;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: AdvisorColors.ink),
          ),
          const Expanded(
            child: Text(
              'Agenda',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AdvisorColors.ink,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: onHours,
            icon: const Icon(Icons.schedule_outlined, size: 18),
            label: const Text('Hours'),
            style: TextButton.styleFrom(
              foregroundColor: AdvisorColors.ink,
              padding: const EdgeInsets.only(right: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateNavigation extends StatelessWidget {
  const _DateNavigation({
    required this.label,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
  });

  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    return AdvisorSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      child: Row(
        children: [
          IconButton(
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left),
            color: AdvisorColors.ink,
            visualDensity: VisualDensity.compact,
          ),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AdvisorColors.ink,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right),
            color: AdvisorColors.ink,
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 3),
          OutlinedButton(
            onPressed: onToday,
            style: OutlinedButton.styleFrom(
              foregroundColor: AdvisorColors.accent,
              side: const BorderSide(color: AdvisorColors.accent),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: const Size(0, 36),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Today'),
          ),
          const SizedBox(width: 6),
        ],
      ),
    );
  }
}

class _ViewSelector extends StatelessWidget {
  const _ViewSelector({required this.value, required this.onChanged});

  final _AgendaView value;
  final ValueChanged<_AgendaView> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F0ED),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: _AgendaView.values.map((view) {
          final selected = view == value;
          final label = switch (view) {
            _AgendaView.day => 'Day',
            _AgendaView.week => 'Week',
            _AgendaView.month => 'Month',
          };
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(view),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? AdvisorColors.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? Colors.white : AdvisorColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.dates,
    required this.selectedDate,
    required this.onSelected,
  });

  final List<DateTime> dates;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelected;

  static const _dayLabels = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

  @override
  Widget build(BuildContext context) {
    return AdvisorSurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: Row(
        children: List.generate(dates.length, (index) {
          final date = dates[index];
          final selected = _isSameDay(date, selectedDate);
          final hasEvents = _hasDemoEvents(date);
          return Expanded(
            child: InkWell(
              onTap: () => onSelected(date),
              borderRadius: BorderRadius.circular(12),
              child: Column(
                children: [
                  Text(
                    _dayLabels[index],
                    style: TextStyle(
                      color: selected
                          ? AdvisorColors.accent
                          : AdvisorColors.secondary,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? AdvisorColors.accent
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${date.day}',
                      style: TextStyle(
                        color: selected ? Colors.white : AdvisorColors.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: hasEvents
                          ? AdvisorColors.accent
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({
    required this.month,
    required this.selectedDate,
    required this.sessions,
    required this.onSelected,
  });

  final DateTime month;
  final DateTime selectedDate;
  final List<AdvisorSession> sessions;
  final ValueChanged<DateTime> onSelected;

  static const _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final offset = DateTime(month.year, month.month, 1).weekday - 1;
    final cellCount = ((offset + daysInMonth + 6) ~/ 7) * 7;

    return AdvisorSurfaceCard(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
      child: Column(
        children: [
          Row(
            children: List.generate(
              7,
              (index) => Expanded(
                child: Center(
                  child: Text(
                    _weekdays[index],
                    style: const TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cellCount,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 46,
            ),
            itemBuilder: (context, index) {
              final dayNumber = index - offset + 1;
              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const SizedBox.shrink();
              }
              final date = DateTime(month.year, month.month, dayNumber);
              final selected = _isSameDay(date, selectedDate);
              final hasEvents = sessions.any(
                (session) => _isSameDay(session.startsAt, date),
              );
              return InkWell(
                onTap: () => onSelected(date),
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? AdvisorColors.accent
                            : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$dayNumber',
                        style: TextStyle(
                          color: selected ? Colors.white : AdvisorColors.ink,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: hasEvents
                            ? AdvisorColors.accent
                            : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DayTimeline extends StatelessWidget {
  const _DayTimeline({
    required this.date,
    required this.sessions,
    required this.onSessionTap,
  });

  final DateTime date;
  final List<AdvisorSession> sessions;
  final ValueChanged<AdvisorSession> onSessionTap;

  @override
  Widget build(BuildContext context) {
    return AdvisorSurfaceCard(
      padding: const EdgeInsets.fromLTRB(12, 14, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _longDate(date),
            style: const TextStyle(
              color: AdvisorColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Divider(height: 22, color: AdvisorColors.border),
          if (sessions.isEmpty)
            _EmptyDayTimeline(date: date)
          else
            ...List.generate(10, (index) {
              final hour = 8 + index;
              final session = sessions.cast<AdvisorSession?>().firstWhere(
                (item) => item!.startsAt.hour == hour,
                orElse: () => null,
              );
              return Column(
                children: [
                  _TimelineHourRow(
                    hour: hour,
                    session: session,
                    onTap: session == null ? null : () => onSessionTap(session),
                  ),
                  if (hour == 9 &&
                      _isSameDay(date, AdvisorSession.maria.startsAt))
                    const _CurrentTimeLine(),
                ],
              );
            }),
        ],
      ),
    );
  }
}

class _TimelineHourRow extends StatelessWidget {
  const _TimelineHourRow({
    required this.hour,
    required this.session,
    required this.onTap,
  });

  final int hour;
  final AdvisorSession? session;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hourLabel = hour < 12
        ? '$hour AM'
        : '${hour == 12 ? 12 : hour - 12} PM';
    final event = session;
    return SizedBox(
      height: event == null ? 74 : 82,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 50,
            child: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                hourLabel,
                style: const TextStyle(
                  color: AdvisorColors.ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AdvisorColors.border)),
              ),
              padding: const EdgeInsets.only(top: 4),
              child: event == null
                  ? const SizedBox.expand()
                  : InkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFCE7E1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.videocam_outlined,
                              size: 21,
                              color: AdvisorColors.accent,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    event.clientName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AdvisorColors.ink,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${_time(event.startsAt)}–${_time(event.endsAt)} · Video call',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AdvisorColors.secondary,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentTimeLine extends StatelessWidget {
  const _CurrentTimeLine();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 50, top: 0),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AdvisorColors.accent,
              shape: BoxShape.circle,
            ),
          ),
          const Expanded(
            child: Divider(
              height: 1,
              thickness: 1.5,
              color: AdvisorColors.accent,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AdvisorColors.accent),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              '9:30 AM',
              style: TextStyle(
                color: AdvisorColors.accent,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDayTimeline extends StatelessWidget {
  const _EmptyDayTimeline({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 22),
          child: Center(
            child: Column(
              children: [
                const Icon(
                  Icons.event_available_outlined,
                  size: 30,
                  color: AdvisorColors.secondary,
                ),
                const SizedBox(height: 7),
                const Text(
                  'No sessions scheduled',
                  style: TextStyle(
                    color: AdvisorColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _longDate(date),
                  style: const TextStyle(
                    color: AdvisorColors.secondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        ...List.generate(10, (index) {
          final hour = 8 + index;
          final label = hour < 12
              ? '$hour AM'
              : '${hour == 12 ? 12 : hour - 12} PM';
          return SizedBox(
            height: 54,
            child: Row(
              children: [
                SizedBox(
                  width: 50,
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: AdvisorColors.ink,
                      fontSize: 11,
                    ),
                  ),
                ),
                const Expanded(
                  child: Divider(height: 1, color: AdvisorColors.border),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _SessionsLegend extends StatelessWidget {
  const _SessionsLegend();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 18,
          height: 12,
          decoration: BoxDecoration(
            color: const Color(0xFFFCE7E1),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        const Text(
          'Sessions',
          style: TextStyle(color: AdvisorColors.secondary, fontSize: 12),
        ),
      ],
    );
  }
}

bool _isSameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

bool _hasDemoEvents(DateTime date) =>
    _isSameDay(date, AdvisorSession.maria.startsAt) ||
    _isSameDay(date, AdvisorSession.andres.startsAt);

String _monthName(int month) => const [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
][month - 1];

String _shortDate(DateTime date) =>
    '${_monthName(date.month).substring(0, 3)} ${date.day}';

String _longDate(DateTime date) =>
    '${const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][date.weekday - 1]}, ${_monthName(date.month).substring(0, 3)} ${date.day}, ${date.year}';

String _time(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute == 0
      ? ''
      : ':${date.minute.toString().padLeft(2, '0')}';
  final period = date.hour < 12 ? 'AM' : 'PM';
  return '$hour$minute $period';
}
