import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../services/room_attendance_api_service.dart';

class AdminRoomAttendanceView extends StatefulWidget {
  const AdminRoomAttendanceView({super.key});

  @override
  State<AdminRoomAttendanceView> createState() => _AdminRoomAttendanceViewState();
}

class _AdminRoomAttendanceViewState extends State<AdminRoomAttendanceView> {
  bool _loading = true;
  String? _error;

  Map<String, dynamic>? _dashboard;
  List<Map<String, dynamic>> _mismatches = [];
  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _selectedFloorRooms = [];
  Map<String, dynamic>? _selectedFloor;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  String get _dateStr => _selectedDate.toIso8601String().substring(0, 10);

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final dash = await RoomAttendanceApiService.getDashboard(sessionDate: _dateStr);
      final mism = await RoomAttendanceApiService.getMismatches();
      final reps = await RoomAttendanceApiService.getReports(sessionDate: _dateStr);
      if (mounted) {
        setState(() {
          _dashboard = dash;
          _mismatches = mism;
          _reports = reps;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadFloorRooms(Map<String, dynamic> floor) async {
    setState(() => _selectedFloor = floor);
    try {
      final rooms = await RoomAttendanceApiService.getRooms(floor['id'] as int, sessionDate: _dateStr);
      if (mounted) setState(() => _selectedFloorRooms = rooms);
    } catch (_) {}
  }

  Future<void> _seedC2() async {
    try {
      final res = await RoomAttendanceApiService.seedC2();
      await _loadAll();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'C2 synced: ${res['created_rooms']} new rooms, ${res['created_assignments']} new allocations (${res['exception_count']} exceptions).',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Seed C2 error: $e'), backgroundColor: Colors.red));
    }
  }

  Future<void> _resolveMismatch(int alertId, String status) async {
    try {
      await RoomAttendanceApiService.resolveMismatch(
        alertId: alertId,
        alertStatus: status,
        resolutionNotes: 'Updated by Admin ($status)',
      );
      await _loadAll();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Mismatch #$alertId marked as $status'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    }
  }

  Future<void> _downloadExcel() async {
    try {
      final bytes = await RoomAttendanceApiService.downloadExcel(sessionDate: _dateStr);
      final saveUri = await FilePicker.saveFile(
        dialogTitle: 'Save Room Attendance Excel Report',
        fileName: 'Room_Attendance_$_dateStr.xlsx',
        bytes: bytes,
      );
      if (saveUri != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved to $saveUri'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export error: $e'), backgroundColor: Colors.red));
    }
  }

  Widget _kpiCard(String label, String value, Color color) {
    return Container(
      width: 165,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hostel Room Attendance (C2)', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                    Text('Independent room inspection, mismatch alerts, and allocations.', style: TextStyle(color: Color(0xFF64748B))),
                  ],
                ),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2025),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setState(() => _selectedDate = picked);
                          _loadAll();
                        }
                      },
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(_dateStr),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(onPressed: _seedC2, icon: const Icon(Icons.sync), label: const Text('Sync C2 Rooms')),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _downloadExcel,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                      icon: const Icon(Icons.download),
                      label: const Text('Export Excel'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_dashboard != null)
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _kpiCard('Total Floors', '${_dashboard!['total_floors']}', const Color(0xFF1E3A8A)),
                  _kpiCard('Total Rooms', '${_dashboard!['total_rooms']}', const Color(0xFF0F172A)),
                  _kpiCard('Assigned Students', '${_dashboard!['total_assigned_students']}', const Color(0xFF334155)),
                  _kpiCard('Verified Present', '${_dashboard!['verified_present_students']}', Colors.green.shade700),
                  _kpiCard('Not Yet Verified', '${_dashboard!['not_yet_verified']}', Colors.blueGrey),
                  _kpiCard('Mismatch Alerts', '${_dashboard!['room_mismatch_count']}', Colors.orange.shade800),
                  _kpiCard('Completion', '${_dashboard!['completion_percentage']}%', const Color(0xFF2563EB)),
                ],
              ),
            const SizedBox(height: 16),
            const TabBar(
              labelColor: Color(0xFF1E3A8A),
              tabs: [
                Tab(text: 'C2 Floors & Rooms'),
                Tab(text: 'Mismatch Monitoring'),
                Tab(text: 'Room Attendance Logs'),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                      : TabBarView(
                          children: [
                            // Tab 1: Floors & Rooms
                            Row(
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: ListView(
                                    children: ((_dashboard?['floors'] as List?) ?? []).map((f) {
                                      final fl = Map<String, dynamic>.from(f as Map);
                                      final isSel = _selectedFloor?['id'] == fl['id'];
                                      return Card(
                                        color: isSel ? Colors.blue.shade50 : Colors.white,
                                        child: ListTile(
                                          onTap: () => _loadFloorRooms(fl),
                                          title: Text('${fl['floor_name']} (${fl['room_series_prefix']}00 Series)',
                                              style: const TextStyle(fontWeight: FontWeight.bold)),
                                          subtitle: Text(
                                            'Rooms: ${fl['total_rooms']} • Assigned: ${fl['total_allocated_students']} • Present: ${fl['verified_present']} • Mismatch: ${fl['mismatch_alerts']}',
                                          ),
                                          trailing: Text('${fl['completion_percentage']}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  flex: 6,
                                  child: _selectedFloor == null
                                      ? const Center(child: Text('Select a floor on the left to inspect its rooms.'))
                                      : ListView.builder(
                                          itemCount: _selectedFloorRooms.length,
                                          itemBuilder: (_, i) {
                                            final rm = _selectedFloorRooms[i];
                                            return Card(
                                              child: ListTile(
                                                title: Text('Room ${rm['room_number']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                                subtitle: Text(
                                                  'Assigned: ${rm['assigned_count']} • Present: ${rm['verified_present']} • Pending: ${rm['not_yet_verified']} • Mismatches: ${rm['mismatch_count']}',
                                                ),
                                                trailing: Chip(label: Text(rm['session_status'] ?? 'Not Started')),
                                              ),
                                            );
                                          },
                                        ),
                                ),
                              ],
                            ),

                            // Tab 2: Mismatches
                            _mismatches.isEmpty
                                ? const Center(child: Text('No room mismatch alerts recorded.'))
                                : ListView.builder(
                                    itemCount: _mismatches.length,
                                    itemBuilder: (_, i) {
                                      final m = _mismatches[i];
                                      return Card(
                                        child: ListTile(
                                          leading: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
                                          title: Text('${m['student_name']} (${m['student_id'] ?? m['roll_number']})'),
                                          subtitle: Text(
                                            'Official: ${m['official_room']} → Observed: ${m['observed_room']} • Status: ${m['alert_status']}',
                                          ),
                                          trailing: Wrap(
                                            spacing: 6,
                                            children: [
                                              OutlinedButton(
                                                onPressed: () => _resolveMismatch(m['id'] as int, 'Resolved'),
                                                child: const Text('Resolve'),
                                              ),
                                              ElevatedButton(
                                                onPressed: () => _resolveMismatch(m['id'] as int, 'Approved Room Transfer'),
                                                child: const Text('Approve Transfer'),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),

                            // Tab 3: Reports
                            _reports.isEmpty
                                ? const Center(child: Text('No room attendance records for selected date.'))
                                : ListView.builder(
                                    itemCount: _reports.length,
                                    itemBuilder: (_, i) {
                                      final r = _reports[i];
                                      return Card(
                                        child: ListTile(
                                          title: Text('${r['student_name']} (${r['student_id'] ?? r['roll_number']})'),
                                          subtitle: Text(
                                            'Observed Room: ${r['observed_room']} • Official: ${r['official_room']} • ${r['attendance_status']} • ${r['verification_method']}',
                                          ),
                                          trailing: Text(r['session_type'] ?? ''),
                                        ),
                                      );
                                    },
                                  ),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
