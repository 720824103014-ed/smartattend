import 'dart:convert';

import 'package:flutter/material.dart';

import 'services/api_service.dart';
import 'database/database_provider.dart';
import 'services/local_database_service.dart';
import 'attendance_reports_screen.dart';
import 'verification_screen.dart';
import 'manual_attendance_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final LocalDatabaseService _databaseService = LocalDatabaseService(
    appDatabase,
  );

  List<Map<String, dynamic>> _studentsFromDatabase = [];
  List<Map<String, dynamic>> _mealsFromDatabase = [];

  bool _isLoading = true;
  String? _loadError;

  Map<String, dynamic>? _serverSummary;
  bool _isServerLoading = true;
  String? _serverError;
  String? _userRole;

  String _selectedMeal = 'All';
  String _filterCollege = 'All';
  String _filterDepartment = 'All';
  String _filterYear = 'All';

  final List<String> meals = ['All', 'Breakfast', 'Lunch', 'Snacks', 'Dinner'];

  final List<String> colleges = ['All', 'College A', 'College B'];

  final List<String> departments = [
    'All',
    'CSE',
    'ECE',
    'ME',
    'Civil',
    'EEE',
    'Other',
  ];

  final List<String> years = ['All', '1', '2', '3', '4'];

  @override
  void initState() {
    super.initState();
    _loadDatabaseData();
    _loadServerSummary();
  }

  String get _today {
    final now = DateTime.now();
    return '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  List<Map<String, dynamic>> get _allStudents => _studentsFromDatabase;

  List<Map<String, dynamic>> get _todayLogs => _mealsFromDatabase.where((log) {
    final value = log['date']?.toString();
    return value != null && value.startsWith(_today);
  }).toList();

  Future<void> _loadServerSummary() async {
    if (mounted) {
      setState(() {
        _isServerLoading = true;
        _serverError = null;
      });
    }

    try {
      final user = await ApiService.getCurrentUser();
      final role = user['role']?.toString().toLowerCase();

      if (role != 'admin' && role != 'warden') {
        throw Exception('Unsupported account role.');
      }

      final summary = await ApiService.getDashboardSummary(role: role!);

      if (!mounted) return;

      setState(() {
        _userRole = role;
        _serverSummary = summary;
        _serverError = null;
        _isServerLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _serverError = error.toString();
        _isServerLoading = false;
      });
    }
  }

  Future<void> _refreshDashboard() async {
    await Future.wait([_loadDatabaseData(), _loadServerSummary()]);
  }

  Future<void> _loadDatabaseData() async {
    try {
      final students = await _databaseService.getStudents();
      final mealLogs = await _databaseService.getMealLogs();

      if (!mounted) return;

      setState(() {
        _studentsFromDatabase = students.map((student) {
          return <String, dynamic>{
            'id': student.studentUuid,
            'name': student.name,
            'rollNo': student.rollNumber,
            'college': student.college ?? '',
            'department': student.department ?? '',
            'year': student.year?.toString() ?? '',
          };
        }).toList();

        _mealsFromDatabase = mealLogs.map((log) {
          return <String, dynamic>{
            'studentId': log.studentUuid,
            'name': log.name,
            'rollNo': log.rollNumber,
            'college': log.college ?? '',
            'department': log.department ?? '',
            'year': log.year?.toString() ?? '',
            'meal': log.meal,
            'date': log.date.toString(),
            'timestamp': log.timestamp.toIso8601String(),
          };
        }).toList();

        _isLoading = false;
        _loadError = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _loadError = error.toString();
      });
    }
  }

  Future<void> _openAttendanceReports() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => const AttendanceReportsScreen()),
    );
  }

  Future<void> _openFaceAttendance() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => const VerificationScreen()),
    );
    if (mounted) await _refreshDashboard();
  }

  Future<void> _openManualAttendance() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => const ManualAttendanceScreen()),
    );
    if (mounted) await _refreshDashboard();
  }

  Future<void> _openStudentEnrollment() async {
    await Navigator.pushNamed(context, '/enrollment');
    if (mounted) await _refreshDashboard();
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildRoleActions() {
    if (_isServerLoading || _userRole == null) {
      return const SizedBox.shrink();
    }
    final isAdmin = _userRole == 'admin';
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isAdmin ? 'ADMIN ACTIONS' : 'WARDEN ACTIONS',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (isAdmin) ...[
              _actionButton(
                label: 'Add Student',
                icon: Icons.person_add_alt_1,
                color: Colors.indigo,
                onPressed: _openStudentEnrollment,
              ),
              const SizedBox(height: 8),
              _actionButton(
                label: 'Register Student Face',
                icon: Icons.face,
                color: Colors.blue.shade800,
                onPressed: _openStudentEnrollment,
              ),
              const SizedBox(height: 8),
            ],
            _actionButton(
              label: 'Face Attendance',
              icon: Icons.face_retouching_natural,
              color: Colors.teal.shade800,
              onPressed: _openFaceAttendance,
            ),
            if (!isAdmin) ...[
              const SizedBox(height: 8),
              _actionButton(
                label: 'Manual Attendance by Register Number',
                icon: Icons.edit_note,
                color: Colors.deepOrange.shade700,
                onPressed: _openManualAttendance,
              ),
            ],
            const SizedBox(height: 8),
            _actionButton(
              label: isAdmin
                  ? 'Attendance Reports / Calendar'
                  : 'Attendance Calendar Summary',
              icon: Icons.calendar_month,
              color: Colors.deepPurple,
              onPressed: _openAttendanceReports,
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredStudents {
    return _allStudents.where((student) {
      if (_filterCollege != 'All' && student['college'] != _filterCollege) {
        return false;
      }

      if (_filterDepartment != 'All' &&
          student['department'] != _filterDepartment) {
        return false;
      }

      if (_filterYear != 'All' && student['year'] != _filterYear) {
        return false;
      }

      return true;
    }).toList();
  }

  int _presentCount(String meal) {
    final students = _filteredStudents;

    final logs = _todayLogs.where((log) {
      if (meal != 'All' && log['meal'] != meal) {
        return false;
      }

      return students.any((student) => student['id'] == log['studentId']);
    });

    return logs.map((log) => log['studentId']).toSet().length;
  }

  @override
  Widget build(BuildContext context) {
    final total = _filteredStudents.length;
    final present = _presentCount(_selectedMeal);
    final absent = (total - present).clamp(0, total);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Dashboard'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh dashboard',
            onPressed: _refreshDashboard,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 44,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load dashboard data from SQLite.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(_loadError!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _loadDatabaseData,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _refreshDashboard,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 20),
                children: [
                  // FILTER SECTION
                  Container(
                    padding: const EdgeInsets.all(12),
                    color: Colors.indigo.shade50,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _selectedMeal,
                                decoration: const InputDecoration(
                                  labelText: 'Meal',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                items: meals.map((meal) {
                                  return DropdownMenuItem(
                                    value: meal,
                                    child: Text(meal),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value == null) return;
                                  setState(() {
                                    _selectedMeal = value;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _filterCollege,
                                decoration: const InputDecoration(
                                  labelText: 'College',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                items: colleges.map((college) {
                                  return DropdownMenuItem(
                                    value: college,
                                    child: Text(college),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value == null) return;
                                  setState(() {
                                    _filterCollege = value;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _filterDepartment,
                                decoration: const InputDecoration(
                                  labelText: 'Department',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                items: departments.map((department) {
                                  return DropdownMenuItem(
                                    value: department,
                                    child: Text(department),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value == null) return;
                                  setState(() {
                                    _filterDepartment = value;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _filterYear,
                                decoration: const InputDecoration(
                                  labelText: 'Year',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                items: years.map((year) {
                                  return DropdownMenuItem(
                                    value: year,
                                    child: Text(
                                      year == 'All' ? 'All' : '$year Year',
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value == null) return;
                                  setState(() {
                                    _filterYear = value;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ROLE-BASED ACTIONS (does not replace the dashboard/calendar)
                  _buildRoleActions(),

                  // SUMMARY CARDS
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        _buildCard('Total', total, Colors.blue),
                        const SizedBox(width: 8),
                        _buildCard('Present', present, Colors.green),
                        const SizedBox(width: 8),
                        _buildCard('Absent', absent, Colors.red),
                      ],
                    ),
                  ),

                  // SERVER SUMMARY
                  _buildServerSummaryCard(),

                  // MEAL-WISE SUMMARY
                  if (_selectedMeal == 'All')
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Today's Meal-wise Summary",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...['Breakfast', 'Lunch', 'Snacks', 'Dinner'].map((
                            meal,
                          ) {
                            return Card(
                              child: ListTile(
                                leading: const Icon(Icons.restaurant),
                                title: Text(meal),
                                trailing: Text(
                                  '${_presentCount(meal)} Present',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),

                  const Divider(),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedMeal == 'All'
                              ? 'All Present Today'
                              : 'Present - $_selectedMeal',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text('$present students'),
                      ],
                    ),
                  ),

                  _buildPresentList(),
                ],
              ),
            ),
    );
  }

  Widget _buildServerSummaryCard() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cloud_done, color: Colors.indigo),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'FastAPI Server Summary'
                    '${_userRole == null ? '' : ' (${_userRole!.toUpperCase()})'}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (!_isServerLoading &&
                    _serverError == null &&
                    _serverSummary != null)
                  const Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
            const SizedBox(height: 8),
            if (_isServerLoading) const LinearProgressIndicator(),
            if (_serverError != null) ...[
              Text(
                'Could not load server summary.',
                style: TextStyle(color: Colors.red.shade700),
              ),
              const SizedBox(height: 4),
              Text(_serverError!, style: const TextStyle(fontSize: 12)),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _loadServerSummary,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ),
            ],
            if (!_isServerLoading &&
                _serverError == null &&
                _serverSummary != null) ...[
              const Text('Connected successfully. Server response:'),
              const SizedBox(height: 8),
              ..._serverSummary!.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          entry.key,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          entry.value is Map || entry.value is List
                              ? jsonEncode(entry.value)
                              : entry.value?.toString() ?? '—',
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String title, int count, Color color) {
    return Expanded(
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(title, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPresentList() {
    final filteredStudents = _filteredStudents;

    final filteredLogs = _todayLogs.where((log) {
      if (_selectedMeal != 'All' && log['meal'] != _selectedMeal) {
        return false;
      }

      return filteredStudents.any(
        (student) => student['id'] == log['studentId'],
      );
    }).toList();

    final Map<dynamic, Map<String, dynamic>> uniqueLogs = {};

    for (final log in filteredLogs) {
      uniqueLogs[log['studentId']] = log;
    }

    if (uniqueLogs.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.no_meals_outlined, size: 42, color: Colors.grey),
            SizedBox(height: 8),
            Text(
              'No attendance records found for this selection.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: uniqueLogs.values.map((log) {
        final timestamp = DateTime.tryParse(log['timestamp']?.toString() ?? '');

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(log['name']?.toString() ?? 'Unknown student'),
            subtitle: Text(
              'Roll No: ${log['rollNo'] ?? '—'}\n'
              'Meal: ${log['meal'] ?? '—'}',
            ),
            isThreeLine: true,
            trailing: timestamp == null
                ? null
                : Text(
                    TimeOfDay.fromDateTime(timestamp).format(context),

                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
          ),
        );
      }).toList(),
    );
  }
}
