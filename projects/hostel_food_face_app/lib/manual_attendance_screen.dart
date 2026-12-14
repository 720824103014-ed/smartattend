import 'package:flutter/material.dart';

import 'services/api_service.dart';

/// Manual attendance entry for an authenticated admin or warden.
/// The server handles permissions and prevents duplicate attendance.
class ManualAttendanceScreen extends StatefulWidget {
  const ManualAttendanceScreen({super.key});

  @override
  State<ManualAttendanceScreen> createState() => _ManualAttendanceScreenState();
}

class _ManualAttendanceScreenState extends State<ManualAttendanceScreen> {
  final TextEditingController _registerController = TextEditingController();

  static const List<String> _meals = ['Breakfast', 'Lunch', 'Snacks', 'Dinner'];

  String _meal = 'Lunch';

  List<Map<String, dynamic>> _students = [];
  Map<String, dynamic>? _student;

  bool _loadingStudents = true;
  bool _searching = false;
  bool _submitting = false;

  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  @override
  void dispose() {
    _registerController.dispose();
    super.dispose();
  }

  String _value(Map<String, dynamic> student, List<String> keys) {
    for (final key in keys) {
      final value = student[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }

    return '';
  }

  Future<void> _loadStudents() async {
    setState(() {
      _loadingStudents = true;
      _error = null;
      _student = null;
    });

    try {
      final students = await ApiService.getStudents();

      if (!mounted) return;

      setState(() {
        _students = students;
        _loadingStudents = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadingStudents = false;
        _error = 'Could not load students: $e';
      });
    }
  }

  void _searchStudent() {
    final query = _registerController.text.trim().toLowerCase();

    if (query.isEmpty) {
      _message('Enter a register number first.', Colors.orange);
      return;
    }

    setState(() {
      _searching = true;
      _student = null;
    });

    final matches = _students.where((student) {
      final registerNumber = _value(student, [
        'roll_number',
        'rollNumber',
        'rollNo',
        'register_number',
        'registerNumber',
      ]);

      return registerNumber.toLowerCase() == query;
    }).toList();

    if (!mounted) return;

    setState(() {
      _student = matches.isEmpty ? null : matches.first;
      _searching = false;
    });

    if (matches.isEmpty) {
      _message('No student found for that register number.', Colors.red);
    }
  }

  Future<void> _submitAttendance() async {
    final student = _student;

    if (student == null || _submitting) return;

    final uuid = _value(student, ['student_uuid', 'studentUuid', 'id']);

    if (uuid.isEmpty) {
      _message('This student record has no student UUID.', Colors.red);
      return;
    }

    setState(() {
      _submitting = true;
    });

    final now = DateTime.now();

    final date =
        '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    try {
      // The backend remains responsible for authorization
      // and duplicate attendance prevention.
      await ApiService.recordAttendance(
        studentUuid: uuid,
        meal: _meal,
        date: date,
        verificationMethod: 'Manual',
      );

      if (!mounted) return;

      _message(
        '${_value(student, ['name'])} — $_meal attendance recorded.',
        Colors.green,
      );

      setState(() {
        _student = null;
      });

      _registerController.clear();
    } catch (e) {
      if (!mounted) return;

      final errorText = e.toString();
      final lowerError = errorText.toLowerCase();

      if (errorText.contains('409') || lowerError.contains('already')) {
        _message(
          'Attendance already exists for this student and meal today.',
          Colors.orange,
        );
      } else if (errorText.contains('403')) {
        _message(
          'Your account is not permitted to record attendance for this student.',
          Colors.red,
        );
      } else {
        _message('Attendance was not recorded: $errorText', Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  void _message(String text, Color color) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), backgroundColor: color));
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value.isEmpty ? '—' : value)),
        ],
      ),
    );
  }

  Widget _buildStudentCard(Map<String, dynamic> student) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.person, color: Colors.indigo),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Matching Student',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _detail('Name', _value(student, ['name'])),
            _detail(
              'Register number',
              _value(student, [
                'roll_number',
                'rollNumber',
                'rollNo',
                'register_number',
                'registerNumber',
              ]),
            ),
            _detail('College', _value(student, ['college'])),
            _detail('Department', _value(student, ['department'])),
            _detail('Year', _value(student, ['year'])),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _meal,
              decoration: const InputDecoration(
                labelText: 'Meal',
                border: OutlineInputBorder(),
              ),
              items: _meals.map((meal) {
                return DropdownMenuItem<String>(value: meal, child: Text(meal));
              }).toList(),
              onChanged: _submitting
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() {
                          _meal = value;
                        });
                      }
                    },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _submitting ? null : _submitAttendance,
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_circle),
                label: Text(
                  _submitting ? 'Submitting...' : 'Submit Attendance',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final student = _student;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manual Attendance'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadingStudents ? null : _loadStudents,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh students',
          ),
        ],
      ),
      body: _loadingStudents
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _loadStudents,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Search student by register number',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _registerController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _searchStudent(),
                  decoration: InputDecoration(
                    labelText: 'Register number',
                    hintText: 'Enter exact register number',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.badge_outlined),
                    suffixIcon: IconButton(
                      onPressed: _searching ? null : _searchStudent,
                      icon: const Icon(Icons.search),
                      tooltip: 'Search',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _searching ? null : _searchStudent,
                    icon: const Icon(Icons.search),
                    label: const Text('Search Student'),
                  ),
                ),
                if (student != null) ...[
                  const SizedBox(height: 20),
                  _buildStudentCard(student),
                ],
                const SizedBox(height: 12),
                Text(
                  '${_students.length} students available to your account',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.blueGrey),
                ),
              ],
            ),
    );
  }
}
