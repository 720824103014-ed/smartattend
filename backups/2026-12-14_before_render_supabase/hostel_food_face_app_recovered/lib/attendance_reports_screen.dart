import 'package:flutter/material.dart';

import 'services/api_service.dart';

class AttendanceReportsScreen extends StatefulWidget {
  const AttendanceReportsScreen({super.key});

  @override
  State<AttendanceReportsScreen> createState() =>
      _AttendanceReportsScreenState();
}

class _AttendanceReportsScreenState extends State<AttendanceReportsScreen> {
  DateTime _selectedDate = DateTime.now();
  DateTime _focusedDate = DateTime.now();

  String _reportType = 'Daily';

  Map<String, dynamic> _report = {};
  bool _loading = false;
  String? _error;

  static const List<String> _meals = ['Breakfast', 'Lunch', 'Snacks', 'Dinner'];

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  // Formats a date for the backend: YYYY-MM-DD.
  String _apiDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }

  // Formats a date for display.
  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Future<void> _loadReport() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      late final Map<String, dynamic> result;

      if (_reportType == 'Daily') {
        result = await ApiService.getDailyReport(_selectedDate);
      } else if (_reportType == 'Monthly') {
        result = await ApiService.getMonthlyReport(
          _focusedDate.year,
          _focusedDate.month,
        );
      } else {
        result = await ApiService.getYearlyReport(_focusedDate.year);
      }

      if (!mounted) return;

      setState(() {
        _report = result;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _selectDate(DateTime date) async {
    setState(() {
      _selectedDate = date;
      _focusedDate = date;
      _reportType = 'Daily';
    });

    await _loadReport();
  }

  Future<void> _changePeriod(int amount) async {
    setState(() {
      if (_reportType == 'Monthly') {
        _focusedDate = DateTime(
          _focusedDate.year,
          _focusedDate.month + amount,
          1,
        );
      } else {
        _focusedDate = DateTime(
          _focusedDate.year + amount,
          _focusedDate.month,
          1,
        );
      }

      _selectedDate = _focusedDate;
    });

    await _loadReport();
  }

  Future<void> _changeReportType(String type) async {
    setState(() {
      _reportType = type;
    });

    await _loadReport();
  }

  List<Map<String, dynamic>> get _records {
    final raw = _report['records'];

    if (raw is! List) return [];

    return raw
        .whereType<Map>()
        .map((item) {
          return Map<String, dynamic>.from(item);
        })
        .where((item) {
          if (_reportType != 'Daily') return true;

          return item['date']?.toString() == _apiDate(_selectedDate);
        })
        .toList();
  }

  int _mealCount(String meal) {
    // Prefer counts calculated by the backend.
    final counts = _report['meal_counts'];

    if (counts is Map) {
      final value = counts[meal];

      if (value is num) {
        return value.toInt();
      }
    }

    // Fallback for responses without meal_counts.
    return _records.where((record) {
      return record['meal']?.toString().toLowerCase() == meal.toLowerCase();
    }).length;
  }

  int _numberFromReport(String key) {
    final value = _report[key];

    if (value is num) return value.toInt();

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  String get _periodLabel {
    if (_reportType == 'Daily') {
      return _formatDate(_selectedDate);
    }

    if (_reportType == 'Monthly') {
      const months = [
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
      ];

      return '${months[_focusedDate.month - 1]} ${_focusedDate.year}';
    }

    return '${_focusedDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    final total = _numberFromReport('total_meal_attendances');
    final uniqueStudents = _numberFromReport('unique_students');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Reports'),
        actions: [
          IconButton(
            tooltip: 'Refresh report',
            onPressed: _loading ? null : _loadReport,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: _buildReportSelector(),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? _buildErrorView()
                  : RefreshIndicator(
                      onRefresh: _loadReport,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        children: [
                          if (_reportType == 'Daily')
                            _buildCalendar()
                          else
                            _buildPeriodNavigation(),
                          const SizedBox(height: 16),
                          Text(
                            _reportType == 'Daily'
                                ? 'Attendance on $_periodLabel'
                                : _reportType == 'Monthly'
                                ? 'Monthly Report: $_periodLabel'
                                : 'Yearly Report: $_periodLabel',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _summaryCard(
                                  'Total Meal Attendances',
                                  '$total',
                                  Icons.restaurant,
                                  Colors.blue,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _summaryCard(
                                  'Unique Students',
                                  '$uniqueStudents',
                                  Icons.people,
                                  Colors.green,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Meal-wise Attendance',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ..._meals.map(
                            (meal) => Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  child: Icon(_mealIcon(meal)),
                                ),
                                title: Text(meal),
                                trailing: Text(
                                  '${_mealCount(meal)}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Attendance Records (${_records.length})',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (_records.isEmpty)
                            const Card(
                              child: Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(
                                  child: Text(
                                    'No attendance records for this period.',
                                  ),
                                ),
                              ),
                            )
                          else
                            ..._records.map(_buildAttendanceRecord),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportSelector() {
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(
          value: 'Daily',
          label: Text('Daily'),
          icon: Icon(Icons.today),
        ),
        ButtonSegment(
          value: 'Monthly',
          label: Text('Monthly'),
          icon: Icon(Icons.calendar_month),
        ),
        ButtonSegment(
          value: 'Yearly',
          label: Text('Yearly'),
          icon: Icon(Icons.date_range),
        ),
      ],
      selected: {_reportType},
      onSelectionChanged: (selection) {
        _changeReportType(selection.first);
      },
    );
  }

  Widget _buildCalendar() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Attendance Date',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            CalendarDatePicker(
              key: ValueKey('${_selectedDate.year}-${_selectedDate.month}'),
              initialDate: _selectedDate,
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
              onDateChanged: _selectDate,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodNavigation() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              tooltip: 'Previous ${_reportType.toLowerCase()}',
              onPressed: () => _changePeriod(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              _periodLabel,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              tooltip: 'Next ${_reportType.toLowerCase()}',
              onPressed: () => _changePeriod(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 50),
        const Icon(Icons.error_outline, color: Colors.red, size: 48),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Could not load attendance report',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        SelectableText(_error ?? 'Unknown error', textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton.icon(
            onPressed: _loadReport,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(title, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceRecord(Map<String, dynamic> record) {
    final timestamp = record['timestamp']?.toString() ?? '';
    String time = timestamp;

    try {
      time = TimeOfDay.fromDateTime(DateTime.parse(timestamp).toLocal())
          .format(context);
    } catch (_) {
      if (timestamp.isEmpty) {
        time = 'Time unavailable';
      }
    }

    final name = record['name']?.toString() ?? 'Unknown Student';
    final rollNumber = record['roll_number']?.toString() ?? '-';
    final meal = record['meal']?.toString() ?? '-';
    final date = record['date']?.toString() ?? '-';
    final method = record['verification_method']?.toString() ?? '-';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person)),
        title: Text(name),
        subtitle: Text(
          'Roll No: $rollNumber\n'
          'Meal: $meal\n'
          'Date: $date\n'
          'Verification: $method',
        ),
        isThreeLine: false,
        trailing: SizedBox(
          width: 82,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 20),
              const SizedBox(height: 4),
              Text(
                time,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _mealIcon(String meal) {
    switch (meal.toLowerCase()) {
      case 'breakfast':
        return Icons.free_breakfast;
      case 'lunch':
        return Icons.lunch_dining;
      case 'snacks':
        return Icons.cookie;
      case 'dinner':
        return Icons.dinner_dining;
      default:
        return Icons.restaurant;
    }
  }
}
