import 'package:flutter/material.dart';

import '../models/advisor_booking_request.dart';
import '../widgets/advisor_ui_components.dart';

class AdvisorProposeTimeScreen extends StatefulWidget {
  const AdvisorProposeTimeScreen({super.key, required this.request});

  final AdvisorBookingRequest request;

  @override
  State<AdvisorProposeTimeScreen> createState() =>
      _AdvisorProposeTimeScreenState();
}

class _AdvisorProposeTimeScreenState extends State<AdvisorProposeTimeScreen> {
  late DateTime _selectedDate;
  String? _selectedTime;

  static const _candidateTimes = ['9:00 AM', '11:00 AM', '1:30 PM', '4:00 PM'];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateUtils.dateOnly(
      widget.request.requestedAt.add(const Duration(days: 1)),
    );
    _selectedTime = _availableTimesFor(_selectedDate).firstOrNull;
  }

  bool _isBooked(DateTime date, String time) {
    return _isSameDay(date, DateTime(2026, 12, 2)) && time == '4:00 PM';
  }

  List<String> _availableTimesFor(DateTime date) =>
      _candidateTimes.where((time) => !_isBooked(date, time)).toList();

  void _sendProposal() {
    if (_selectedTime == null) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final dates = List.generate(
      14,
      (index) => DateUtils.dateOnly(
        widget.request.requestedAt.add(Duration(days: index)),
      ),
    );
    return Scaffold(
      backgroundColor: AdvisorColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            _ProposalHeader(onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                children: [
                  _RequestSummary(request: widget.request),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AdvisorColors.accentSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          color: AdvisorColors.accent,
                          size: 19,
                        ),
                        SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'Choose a time that works with your agenda.',
                            style: TextStyle(
                              color: AdvisorColors.ink,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 13),
                  _HorizontalDatePicker(
                    dates: dates,
                    selectedDate: _selectedDate,
                    onSelected: (date) {
                      setState(() {
                        _selectedDate = date;
                        final freeTimes = _availableTimesFor(date);
                        _selectedTime = freeTimes.isEmpty
                            ? null
                            : freeTimes.first;
                      });
                    },
                  ),
                  const SizedBox(height: 19),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Available times',
                          style: TextStyle(
                            color: AdvisorColors.ink,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AdvisorColors.accentSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 15,
                              color: AdvisorColors.ink,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Bogotá (GMT-5)',
                              style: TextStyle(
                                color: AdvisorColors.ink,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _TimeOptionsGrid(
                    selectedTime: _selectedTime,
                    isBooked: (time) => _isBooked(_selectedDate, time),
                    onSelected: (time) => setState(() => _selectedTime = time),
                  ),
                  const SizedBox(height: 17),
                  _AgendaPreview(
                    selectedDate: _selectedDate,
                    selectedTime: _selectedTime,
                    isBooked: (time) => _isBooked(_selectedDate, time),
                  ),
                  const SizedBox(height: 13),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F2EF),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AdvisorColors.accent,
                          size: 20,
                        ),
                        SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'The request stays pending until the client confirms this time.',
                            style: TextStyle(
                              color: AdvisorColors.ink,
                              fontSize: 11,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 7, 18, 14),
              child: AdvisorPrimaryButton(
                label: 'Send proposal',
                onPressed: _selectedTime == null ? null : _sendProposal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProposalHeader extends StatelessWidget {
  const _ProposalHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: AdvisorColors.ink),
            tooltip: 'Back',
          ),
          const Expanded(
            child: Text(
              'Suggest another time',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AdvisorColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _RequestSummary extends StatelessWidget {
  const _RequestSummary({required this.request});

  final AdvisorBookingRequest request;

  @override
  Widget build(BuildContext context) {
    return AdvisorSurfaceCard(
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          AdvisorAvatar(name: request.clientName, radius: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.clientName,
                  style: const TextStyle(
                    color: AdvisorColors.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  request.topic,
                  style: const TextStyle(
                    color: AdvisorColors.secondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Requested: ${_dateTimeLabel(request.requestedAt)}',
                  style: const TextStyle(
                    color: AdvisorColors.ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HorizontalDatePicker extends StatelessWidget {
  const _HorizontalDatePicker({
    required this.dates,
    required this.selectedDate,
    required this.onSelected,
  });

  final List<DateTime> dates;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelected;

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    return AdvisorSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
      child: SizedBox(
        height: 66,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: dates.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final date = dates[index];
            final selected = _isSameDay(date, selectedDate);
            return InkWell(
              onTap: () => onSelected(date),
              borderRadius: BorderRadius.circular(13),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 67,
                decoration: BoxDecoration(
                  color: selected ? AdvisorColors.accent : Colors.white,
                  border: Border.all(
                    color: selected
                        ? AdvisorColors.accent
                        : AdvisorColors.border,
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _weekdays[date.weekday - 1],
                      style: TextStyle(
                        color: selected ? Colors.white : AdvisorColors.ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_months[date.month - 1]} ${date.day}',
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : AdvisorColors.secondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TimeOptionsGrid extends StatelessWidget {
  const _TimeOptionsGrid({
    required this.selectedTime,
    required this.isBooked,
    required this.onSelected,
  });

  final String? selectedTime;
  final bool Function(String time) isBooked;
  final ValueChanged<String> onSelected;

  static const _times = ['9:00 AM', '11:00 AM', '1:30 PM', '4:00 PM'];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _times.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 48,
        crossAxisSpacing: 9,
        mainAxisSpacing: 8,
      ),
      itemBuilder: (context, index) {
        final time = _times[index];
        final booked = isBooked(time);
        final selected = selectedTime == time;
        return OutlinedButton(
          onPressed: booked ? null : () => onSelected(time),
          style: OutlinedButton.styleFrom(
            backgroundColor: selected ? AdvisorColors.accent : Colors.white,
            foregroundColor: selected ? Colors.white : AdvisorColors.ink,
            disabledBackgroundColor: const Color(0xFFF2EFED),
            disabledForegroundColor: AdvisorColors.secondary,
            side: BorderSide(
              color: selected ? AdvisorColors.accent : AdvisorColors.border,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
          child: Text(
            booked ? '$time · Booked' : time,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        );
      },
    );
  }
}

class _AgendaPreview extends StatelessWidget {
  const _AgendaPreview({
    required this.selectedDate,
    required this.selectedTime,
    required this.isBooked,
  });

  final DateTime selectedDate;
  final String? selectedTime;
  final bool Function(String time) isBooked;

  @override
  Widget build(BuildContext context) {
    final isDec2 = _isSameDay(selectedDate, DateTime(2026, 12, 2));
    final rows = <_PreviewRow>[
      _PreviewRow('9:00 AM', isBooked('9:00 AM') ? 'Booked' : 'Available'),
      _PreviewRow('11:00 AM', isBooked('11:00 AM') ? 'Booked' : 'Available'),
      if (isDec2)
        const _PreviewRow('12:00 PM', 'Andres Lopez · 12:00 PM', booked: true),
      _PreviewRow('1:30 PM', isBooked('1:30 PM') ? 'Booked' : 'Available'),
      _PreviewRow(
        '4:00 PM',
        isBooked('4:00 PM') ? 'Booked' : 'Available',
        booked: isBooked('4:00 PM'),
      ),
    ];

    return AdvisorSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AdvisorColors.accentSoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.calendar_month_outlined,
                  color: AdvisorColors.accent,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Agenda preview',
                    style: TextStyle(
                      color: AdvisorColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    _longDate(selectedDate),
                    style: const TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...rows.map(
            (row) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 68,
                    child: Text(
                      row.time,
                      style: const TextStyle(
                        color: AdvisorColors.secondary,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: row.booked
                            ? AdvisorColors.accentSoft
                            : row.time == selectedTime
                            ? const Color(0xFFF7F2EF)
                            : Colors.white,
                        border: Border.all(
                          color: row.time == selectedTime
                              ? AdvisorColors.accent
                              : AdvisorColors.border,
                        ),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        row.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: row.booked
                              ? AdvisorColors.ink
                              : AdvisorColors.secondary,
                          fontSize: 10,
                          fontWeight: row.booked
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewRow {
  const _PreviewRow(this.time, this.label, {this.booked = false});

  final String time;
  final String label;
  final bool booked;
}

String _dateTimeLabel(DateTime date) {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final period = date.hour < 12 ? 'AM' : 'PM';
  return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day} · $hour ${date.minute == 0 ? '' : ':${date.minute.toString().padLeft(2, '0')} '}$period';
}

String _longDate(DateTime date) =>
    '${_dateTimeLabel(date).split(' · ').first}, ${_dateTimeLabel(date).split(' · ')[1]}';

bool _isSameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;
