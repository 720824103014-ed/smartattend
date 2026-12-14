import 'package:flutter/material.dart';

import 'database/app_database.dart';
import 'services/local_database_service.dart';

class DatabaseTestScreen extends StatefulWidget {
  final AppDatabase database;

  const DatabaseTestScreen({super.key, required this.database});

  @override
  State<DatabaseTestScreen> createState() => _DatabaseTestScreenState();
}

class _DatabaseTestScreenState extends State<DatabaseTestScreen> {
  late final LocalDatabaseService _service;

  List<Student> _students = [];

  bool _loading = false;
  String _statusMessage = 'Ready to test the local database.';

  @override
  void initState() {
    super.initState();

    _service = LocalDatabaseService(widget.database);

    _readStudents();
  }

  // Insert one test student into SQLite.
  Future<void> _insertStudent() async {
    if (_loading) return;

    setState(() {
      _loading = true;
      _statusMessage = 'Saving student to SQLite...';
    });

    try {
      // Avoid inserting the same test student twice.
      final existingStudent = await _service.findStudent('TEST001');

      if (existingStudent != null) {
        if (!mounted) return;

        setState(() {
          _statusMessage = 'Test student already exists in SQLite.';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Test student already exists. No duplicate inserted.',
            ),
          ),
        );

        await _readStudents();
        return;
      }

      await _service.saveStudent(
        studentUuid: 'sqlite-test-001',
        name: 'SQLite Test Student',
        rollNumber: 'TEST001',
        college: 'Hindusthan Institute of Technology',
        department: 'CSE',
        year: 3,
      );

      if (!mounted) return;

      setState(() {
        _statusMessage = 'Test student saved successfully in SQLite.';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Student saved successfully in SQLite!'),
          backgroundColor: Colors.green,
        ),
      );

      await _readStudents();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _statusMessage = 'Insert failed: $e';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Insert failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // Read all students from SQLite.
  Future<void> _readStudents() async {
    try {
      final students = await _service.getStudents();

      if (!mounted) return;

      setState(() {
        _students = students;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _statusMessage = 'Unable to read students: $e';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Read failed: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Local SQLite Database Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.storage, size: 64, color: Colors.blue),

            const SizedBox(height: 12),

            const Text(
              'SQLite Database Testing',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            const Text(
              'Use these buttons to test inserting and reading '
              'student records from the local database.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _loading ? null : _insertStudent,
              icon: const Icon(Icons.add),
              label: const Text('INSERT TEST STUDENT'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(14),
              ),
            ),

            const SizedBox(height: 10),

            OutlinedButton.icon(
              onPressed: _loading ? null : _readStudents,
              icon: const Icon(Icons.refresh),
              label: const Text('READ STUDENTS'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(14),
              ),
            ),

            if (_loading) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_statusMessage, style: const TextStyle(fontSize: 14)),
            ),

            const SizedBox(height: 16),

            Text(
              'Students saved: ${_students.length}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const Divider(),

            Expanded(
              child: _students.isEmpty
                  ? const Center(
                      child: Text(
                        'No students found in SQLite.',
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _students.length,
                      itemBuilder: (context, index) {
                        final student = _students[index];

                        return Card(
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.person),
                            ),
                            title: Text(student.name),
                            subtitle: Text(
                              'Roll Number: ${student.rollNumber}\n'
                              'Department: '
                              '${student.department ?? "Not specified"}',
                            ),
                            isThreeLine: true,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
