import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Calendar Demo',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
    ),
    home: const CalendarPage(),
  );
}

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime _focusedDay;
  DateTime? _selectedDay;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  CalendarFormat _format = CalendarFormat.month;
  RangeSelectionMode _rangeMode = RangeSelectionMode.toggledOff;
  String _lastAction = 'Belum ada aksi';

  // API 2 - eventLoader
  final Map<DateTime, List<String>> events = {
    DateTime.utc(2025, 4, 10): ['Meeting', 'Review Kode'],
    DateTime.utc(2025, 4, 14): ['Deadline', 'Presentasi'],
    DateTime.utc(2025, 4, 20): ['Sprint Planning'],
    DateTime.utc(2025, 5, 5): ['Workshop Flutter'],
  };

  @override
  void initState() {
    _focusedDay = DateTime.now();
    super.initState();
  }

  DateTime _normalizeDate(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  // API 2 - eventLoader
  List<String> getEvents(DateTime day) => events[_normalizeDate(day)] ?? [];

  void _toggleRangeMode() {
    setState(() {
      if (_rangeMode == RangeSelectionMode.enforced) {
        _rangeMode = RangeSelectionMode.toggledOff;
        _rangeStart = _rangeEnd = null;
        _lastAction = 'Mode: Single Day';
      } else {
        _rangeMode = RangeSelectionMode.enforced;
        _selectedDay = null;
        _lastAction = 'Mode: Range Selection';
      }
    });
  }

  void _addEvent(DateTime day) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Add Event ${day.day}/${day.month}'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Event name...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() {
                  final key = _normalizeDate(day);
                  events.putIfAbsent(key, () => []).add(controller.text);
                  _lastAction = 'Event "${controller.text}" added';
                });
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedEvents = _selectedDay != null ? getEvents(_selectedDay!) : [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar Demo - 10 API'),
        centerTitle: true,
        actions: [
          Tooltip(
            message: _rangeMode == RangeSelectionMode.enforced
                ? 'Switch to single day'
                : 'Switch to range',
            child: IconButton(
              icon: const Icon(Icons.date_range),
              onPressed: _toggleRangeMode,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Calendar Widget - demonstrates APIs 1-10
            Card(
              child: TableCalendar<String>(
                // API 3 - calendarFormat
                calendarFormat: _format,
                // API 10 - availableCalendarFormats
                availableCalendarFormats: const {
                  CalendarFormat.month: 'Month',
                  CalendarFormat.twoWeeks: '2 Weeks',
                  CalendarFormat.week: 'Week',
                },
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                // API 2 - eventLoader
                eventLoader: getEvents,
                // API 5 - selectedDayPredicate
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                // API 6 - rangeSelectionMode
                rangeSelectionMode: _rangeMode,
                rangeStartDay: _rangeStart,
                rangeEndDay: _rangeEnd,
                // API 1 - onDaySelected
                onDaySelected: (selectedDay, focusedDay) {
                  if (_rangeMode == RangeSelectionMode.enforced) return;
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                    _rangeStart = _rangeEnd = null;
                    _lastAction =
                        'Day selected: ${selectedDay.day}/${selectedDay.month}';
                  });
                },
                // API 7 - onRangeSelected
                onRangeSelected: (start, end, focusedDay) {
                  setState(() {
                    _selectedDay = null;
                    _focusedDay = focusedDay;
                    _rangeStart = start;
                    _rangeEnd = end;
                    _lastAction = end != null
                        ? 'Range: ${start?.day}/${start?.month} - ${end.day}/${end.month}'
                        : 'Range start: ${start?.day}/${start?.month}';
                  });
                },
                onPageChanged: (day) => _focusedDay = day,
                // API 4 - onFormatChanged
                onFormatChanged: (format) {
                  setState(() {
                    _format = format;
                    final name = format == CalendarFormat.month
                        ? 'Month'
                        : format == CalendarFormat.twoWeeks
                        ? '2 Weeks'
                        : 'Week';
                    _lastAction = 'Format: $name';
                  });
                },
                // API 8 - calendarStyle
                calendarStyle: CalendarStyle(
                  selectedDecoration: const BoxDecoration(
                    color: Colors.indigo,
                    shape: BoxShape.circle,
                  ),
                  selectedTextStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  todayDecoration: BoxDecoration(
                    color: Colors.indigo.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: const TextStyle(
                    color: Colors.indigo,
                    fontWeight: FontWeight.bold,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: Colors.orange,
                    shape: BoxShape.circle,
                  ),
                  rangeHighlightColor: Colors.indigo.withOpacity(0.15),
                  rangeStartDecoration: const BoxDecoration(
                    color: Colors.indigo,
                    shape: BoxShape.circle,
                  ),
                  rangeEndDecoration: BoxDecoration(
                    color: Colors.indigo.shade700,
                    shape: BoxShape.circle,
                  ),
                  weekendTextStyle: const TextStyle(color: Colors.red),
                ),
                // API 9 - headerStyle
                headerStyle: HeaderStyle(
                  formatButtonVisible: true,
                  titleCentered: true,
                  formatButtonDecoration: BoxDecoration(
                    color: Colors.indigo,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  formatButtonTextStyle: const TextStyle(color: Colors.white),
                  titleTextStyle: const TextStyle(
                    color: Colors.indigo,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  leftChevronIcon: const Icon(
                    Icons.chevron_left,
                    color: Colors.indigo,
                  ),
                  rightChevronIcon: const Icon(
                    Icons.chevron_right,
                    color: Colors.indigo,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Info Panel
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info, color: Colors.indigo, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _lastAction,
                      style: const TextStyle(
                        color: Colors.indigo,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Event List
            if (_selectedDay != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Events (${selectedEvents.length})',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.indigo,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _addEvent(_selectedDay!),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (selectedEvents.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      'No events',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: selectedEvents.length,
                  itemBuilder: (_, i) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: ListTile(
                      dense: true,
                      title: Text(
                        selectedEvents[i],
                        style: const TextStyle(fontSize: 13),
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete,
                          size: 18,
                          color: Colors.red,
                        ),
                        onPressed: () {
                          setState(() {
                            events[_normalizeDate(_selectedDay!)]?.removeAt(i);
                            _lastAction = 'Event deleted';
                          });
                        },
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
