import 'package:flutter/material.dart';

import 'database/database_provider.dart';

import 'services/local_database_service.dart';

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

  @override
  void initState() {
    super.initState();
    _loadDatabaseData();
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
            'date': log.date,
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

  // Selected filters
  String _selectedMeal = 'All';
  String _filterCollege = 'All';
  String _filterDepartment = 'All';
  String _filterYear = 'All';

  // Filter options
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

  // Today's date in YYYY-MM-DD format
  String get _today {
    final now = DateTime.now();

    return "${now.year}-"
        "${now.month.toString().padLeft(2, '0')}-"
        "${now.day.toString().padLeft(2, '0')}";
  }

  // Student and meal records are now loaded from SQLite.
  List<Map<String, dynamic>> get _allStudents => _studentsFromDatabase;

  List<Map<String, dynamic>> get _todayLogs =>
      _mealsFromDatabase.where((log) => log['date'] == _today).toList();

  // Apply College / Department / Year filters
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

  // Calculate present count
  int _presentCount(String meal) {
    final students = _filteredStudents;

    final logs = _todayLogs.where((log) {
      // If a particular meal is selected
      if (meal != 'All' && log['meal'] != meal) {
        return false;
      }

      // Make sure the logged student belongs
      // to the current filtered student list.
      return students.any((student) => student['id'] == log['studentId']);
    }).toList();

    // Prevent duplicate student counting
    final uniqueStudentIds = <dynamic>{};

    for (final log in logs) {
      uniqueStudentIds.add(log['studentId']);
    }

    return uniqueStudentIds.length;
  }

  @override
  Widget build(BuildContext context) {
    final total = _filteredStudents.length;

    final present = _presentCount(_selectedMeal);

    final absent = (total - present).clamp(0, total);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Dashboard'),
        backgroundColor: Colors.indigo.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh dashboard',
            onPressed: _loadDatabaseData,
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
          : Column(
              children: [
                // =====================================================
                // FILTER SECTION
                // =====================================================

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  color: Colors.indigo.shade50,

                  child: Column(
                    children: [
                      // Meal + College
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
                                return DropdownMenuItem<String>(
                                  value: meal,
                                  child: Text(meal),
                                );
                              }).toList(),

                              onChanged: (value) {
                                if (value == null) {
                                  return;
                                }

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
                                return DropdownMenuItem<String>(
                                  value: college,
                                  child: Text(college),
                                );
                              }).toList(),

                              onChanged: (value) {
                                if (value == null) {
                                  return;
                                }

                                setState(() {
                                  _filterCollege = value;
                                });
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Department + Year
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
                                return DropdownMenuItem<String>(
                                  value: department,
                                  child: Text(department),
                                );
                              }).toList(),

                              onChanged: (value) {
                                if (value == null) {
                                  return;
                                }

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
                                return DropdownMenuItem<String>(
                                  value: year,
                                  child: Text(
                                    year == 'All' ? 'All' : '$year Year',
                                  ),
                                );
                              }).toList(),

                              onChanged: (value) {
                                if (value == null) {
                                  return;
                                }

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

                // =====================================================
                // SUMMARY CARDS
                // =====================================================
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

                // =====================================================
                // MEAL-WISE SUMMARY
                // =====================================================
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
                          final presentCount = _presentCount(meal);

                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.restaurant),

                              title: Text(meal),

                              trailing: Text(
                                '$presentCount Present',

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

                // =====================================================
                // PRESENT STUDENT HEADER
                // =====================================================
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

                // =====================================================
                // PRESENT STUDENT LIST
                // =====================================================
                Expanded(child: _buildPresentList()),
              ],
            ),
    );
  }

  // ===========================================================
  // SUMMARY CARD
  // ===========================================================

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

  // ===========================================================
  // PRESENT STUDENT LIST
  // ===========================================================

  Widget _buildPresentList() {
    final filteredStudents = _filteredStudents;

    final filteredLogs = _todayLogs.where((log) {
      // Meal filter
      if (_selectedMeal != 'All' && log['meal'] != _selectedMeal) {
        return false;
      }

      // Student must exist in filtered list
      return filteredStudents.any(
        (student) => student['id'] == log['studentId'],
      );
    }).toList();

    // Remove duplicate student records
    final Map<dynamic, Map<String, dynamic>> uniqueLogs = {};

    for (final log in filteredLogs) {
      uniqueLogs[log['studentId']] = log;
    }

    final logs = uniqueLogs.values.toList();

    if (logs.isEmpty) {
      return const Center(
        child: Text(
          'No one marked present yet',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: logs.length,

      itemBuilder: (context, index) {
        final log = logs[index];

        return ListTile(
          leading: const CircleAvatar(
            backgroundColor: Colors.green,

            child: Icon(Icons.check, color: Colors.white, size: 18),
          ),

          title: Text(log['name']?.toString() ?? ''),

          subtitle: Text(
            '${log['rollNo'] ?? ''} | '
            '${log['college'] ?? ''} | '
            '${log['department'] ?? ''} | '
            'Year ${log['year'] ?? ''}',
          ),

          trailing: Text(
            log['meal']?.toString() ?? '',

            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        );
      },
    );
  }
}
