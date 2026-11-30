import 'package:flutter/material.dart';

import '../widgets/advisor_ui_components.dart';

class AdvisorHoursScreen extends StatefulWidget {
  const AdvisorHoursScreen({super.key});

  @override
  State<AdvisorHoursScreen> createState() => _AdvisorHoursScreenState();
}

class _AdvisorHoursScreenState extends State<AdvisorHoursScreen> {
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _fullDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  int _selectedDay = 0;
  String _timeZone = 'Bogotá (GMT-5)';
  final Map<int, bool> _dayEnabled = {
    0: true,
    1: true,
    2: true,
    3: true,
    4: true,
    5: false,
    6: false,
  };
  final Map<int, List<_AvailabilitySlot>> _slots = {
    0: [
      _AvailabilitySlot(
        const TimeOfDay(hour: 9, minute: 0),
        const TimeOfDay(hour: 12, minute: 0),
      ),
      _AvailabilitySlot(
        const TimeOfDay(hour: 14, minute: 0),
        const TimeOfDay(hour: 17, minute: 0),
      ),
    ],
    1: [
      _AvailabilitySlot(
        const TimeOfDay(hour: 9, minute: 0),
        const TimeOfDay(hour: 12, minute: 0),
      ),
    ],
    2: [
      _AvailabilitySlot(
        const TimeOfDay(hour: 10, minute: 0),
        const TimeOfDay(hour: 13, minute: 0),
      ),
    ],
    3: [
      _AvailabilitySlot(
        const TimeOfDay(hour: 9, minute: 0),
        const TimeOfDay(hour: 12, minute: 0),
      ),
    ],
    4: [
      _AvailabilitySlot(
        const TimeOfDay(hour: 9, minute: 0),
        const TimeOfDay(hour: 12, minute: 0),
      ),
    ],
    5: <_AvailabilitySlot>[],
    6: <_AvailabilitySlot>[],
  };
  final List<DateTime> _blockedDates = [];

  List<_AvailabilitySlot> get _selectedSlots => _slots[_selectedDay] ?? [];

  Future<TimeOfDay?> _pickTime(TimeOfDay initialTime) {
    return showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(
            context,
          ).colorScheme.copyWith(primary: AdvisorColors.accent),
        ),
        child: child!,
      ),
    );
  }

  Future<void> _editSlot(
    _AvailabilitySlot slot, {
    required bool isStart,
  }) async {
    final value = await _pickTime(isStart ? slot.start : slot.end);
    if (value == null || !mounted) return;
    setState(() {
      if (isStart) {
        slot.start = value;
      } else {
        slot.end = value;
      }
    });
  }

  Future<void> _addBlockedDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: today.add(const Duration(days: 1)),
      firstDate: today,
      lastDate: DateTime(2028, 12, 31),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(
            context,
          ).colorScheme.copyWith(primary: AdvisorColors.accent),
        ),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;
    setState(() {
      if (!_blockedDates.any((blocked) => _sameDay(blocked, date))) {
        _blockedDates.add(date);
        _blockedDates.sort();
      }
    });
  }

  void _save() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Weekly hours saved in this preview.')),
      );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = _dayEnabled[_selectedDay] ?? false;
    return Scaffold(
      backgroundColor: AdvisorColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HoursHeader(onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                children: [
                  AdvisorSurfaceCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.public,
                          color: AdvisorColors.secondary,
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Time zone',
                            style: TextStyle(
                              color: AdvisorColors.secondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _timeZone,
                            icon: const Icon(
                              Icons.keyboard_arrow_down,
                              color: AdvisorColors.ink,
                            ),
                            style: const TextStyle(
                              color: AdvisorColors.ink,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                            items:
                                const [
                                      'Bogotá (GMT-5)',
                                      'Mexico City (GMT-6)',
                                      'Buenos Aires (GMT-3)',
                                      'Madrid (GMT+1)',
                                    ]
                                    .map(
                                      (zone) => DropdownMenuItem(
                                        value: zone,
                                        child: Text(zone),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _timeZone = value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Weekly schedule',
                    style: TextStyle(
                      color: AdvisorColors.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AdvisorSurfaceCard(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 4,
                    ),
                    child: Row(
                      children: List.generate(_days.length, (index) {
                        final isSelected = _selectedDay == index;
                        final hasHours =
                            (_slots[index] ?? []).isNotEmpty &&
                            (_dayEnabled[index] ?? false);
                        return Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _selectedDay = index),
                            borderRadius: BorderRadius.circular(14),
                            child: Column(
                              children: [
                                Container(
                                  width: 39,
                                  height: 52,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AdvisorColors.accent
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(13),
                                    border: isSelected
                                        ? null
                                        : Border.all(
                                            color: AdvisorColors.border,
                                          ),
                                  ),
                                  child: Text(
                                    _days[index],
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : AdvisorColors.ink,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: hasHours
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
                  ),
                  const SizedBox(height: 16),
                  AdvisorSurfaceCard(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _fullDays[_selectedDay],
                                style: const TextStyle(
                                  color: AdvisorColors.ink,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              isEnabled ? 'Available' : 'Unavailable',
                              style: const TextStyle(
                                color: AdvisorColors.secondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Switch.adaptive(
                              value: isEnabled,
                              activeTrackColor: AdvisorColors.accent,
                              activeThumbColor: Colors.white,
                              onChanged: (value) => setState(
                                () => _dayEnabled[_selectedDay] = value,
                              ),
                            ),
                          ],
                        ),
                        if (isEnabled) ...[
                          if (_selectedSlots.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                'No time slots yet. Add a time range to offer sessions on this day.',
                                style: TextStyle(
                                  color: AdvisorColors.secondary,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ..._selectedSlots.map(
                            (slot) => Padding(
                              padding: const EdgeInsets.only(bottom: 9),
                              child: _TimeSlotRow(
                                slot: slot,
                                onStartTap: () =>
                                    _editSlot(slot, isStart: true),
                                onEndTap: () => _editSlot(slot, isStart: false),
                                onRemove: () =>
                                    setState(() => _selectedSlots.remove(slot)),
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => setState(() {
                              _selectedSlots.add(
                                _AvailabilitySlot(
                                  const TimeOfDay(hour: 17, minute: 0),
                                  const TimeOfDay(hour: 18, minute: 0),
                                ),
                              );
                            }),
                            icon: const Icon(Icons.add),
                            label: const Text('Add time slot'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AdvisorColors.accent,
                              side: const BorderSide(
                                color: AdvisorColors.accent,
                              ),
                              minimumSize: const Size.fromHeight(45),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ] else
                          const Padding(
                            padding: EdgeInsets.only(top: 4, bottom: 6),
                            child: Text(
                              'You are not available on this day.',
                              style: TextStyle(
                                color: AdvisorColors.secondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: _addBlockedDate,
                    borderRadius: BorderRadius.circular(17),
                    child: AdvisorSurfaceCard(
                      padding: const EdgeInsets.all(15),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.event_busy_outlined,
                            color: AdvisorColors.ink,
                            size: 25,
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Block dates',
                                  style: TextStyle(
                                    color: AdvisorColors.ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Set days off or one-time exceptions',
                                  style: TextStyle(
                                    color: AdvisorColors.secondary,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: AdvisorColors.secondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_blockedDates.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    ..._blockedDates.map(
                      (date) => Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4F0ED),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _dateText(date),
                                  style: const TextStyle(
                                    color: AdvisorColors.ink,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    setState(() => _blockedDates.remove(date)),
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.close, size: 18),
                                color: AdvisorColors.secondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
              child: AdvisorPrimaryButton(
                label: 'Save changes',
                onPressed: _save,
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
              Navigator.pushReplacementNamed(context, '/advisor/agenda');
              break;
            case 2:
              _showMessage('The clients screen is coming soon.');
              break;
            case 3:
              Navigator.pushNamed(context, '/advisor/profile/setup');
              break;
          }
        },
      ),
    );
  }
}

class _HoursHeader extends StatelessWidget {
  const _HoursHeader({required this.onBack});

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
          ),
          const Expanded(
            child: Text(
              'Weekly schedule',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AdvisorColors.ink,
                fontSize: 18,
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

class _AvailabilitySlot {
  _AvailabilitySlot(this.start, this.end);

  TimeOfDay start;
  TimeOfDay end;
}

class _TimeSlotRow extends StatelessWidget {
  const _TimeSlotRow({
    required this.slot,
    required this.onStartTap,
    required this.onEndTap,
    required this.onRemove,
  });

  final _AvailabilitySlot slot;
  final VoidCallback onStartTap;
  final VoidCallback onEndTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AdvisorColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.access_time,
            color: AdvisorColors.secondary,
            size: 19,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TimeButton(value: slot.start, onTap: onStartTap),
          ),
          const Icon(
            Icons.arrow_forward,
            color: AdvisorColors.secondary,
            size: 17,
          ),
          Expanded(
            child: _TimeButton(value: slot.end, onTap: onEndTap),
          ),
          IconButton(
            onPressed: onRemove,
            visualDensity: VisualDensity.compact,
            color: AdvisorColors.accent,
            icon: const Icon(Icons.delete_outline, size: 20),
          ),
        ],
      ),
    );
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({required this.value, required this.onTap});

  final TimeOfDay value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: AdvisorColors.ink,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        minimumSize: const Size(0, 42),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value.format(context),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

bool _sameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

String _dateText(DateTime date) =>
    '${date.day}/${date.month}/${date.year} · Day blocked';
