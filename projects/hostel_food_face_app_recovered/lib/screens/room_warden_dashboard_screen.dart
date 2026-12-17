import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/room_attendance_api_service.dart';
import '../services/room_sync_service.dart';
import '../services/sync_service.dart';
import 'room_attendance_scan_screen.dart';
import 'room_login_screen.dart';

class RoomWardenDashboardScreen extends StatefulWidget {
  const RoomWardenDashboardScreen({super.key});

  @override
  State<RoomWardenDashboardScreen> createState() => _RoomWardenDashboardScreenState();
}

class _RoomWardenDashboardScreenState extends State<RoomWardenDashboardScreen> {
  bool _loading = true;
  String? _error;

  List<Map<String, dynamic>> _campuses = [];
  int? _selectedCampusId;

  List<Map<String, dynamic>> _hostels = [];
  Map<String, dynamic>? _selectedHostel;

  List<Map<String, dynamic>> _floors = [];
  Map<String, dynamic>? _selectedFloor;

  List<Map<String, dynamic>> _rooms = [];
  Map<String, dynamic>? _selectedRoom;
  List<Map<String, dynamic>> _roomStudents = [];

  int _pendingOfflineCount = 0;
  String _wardenName = 'Room Warden';

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final uname = await ApiService.getSavedUsername();
      if (uname != null && uname.isNotEmpty) _wardenName = uname;

      // Ensure face templates are cached locally in SQLite and flush any queued room events
      await RoomSyncService.instance.flushPendingEvents().catchError((_) => <String, int>{});
      await SyncService.instance.loadFaceCacheFromSqlite();
      if (SyncService.instance.cachedFaces.isEmpty) {
        await SyncService.instance.syncDownStudentsAndTemplates().catchError((_) => <String, int>{});
      }

      await _refreshOfflineCount();
      final campuses = await RoomAttendanceApiService.getCampuses();
      _campuses = campuses;
      if (campuses.isNotEmpty && _selectedCampusId == null) {
        _selectedCampusId = campuses.first['id'] as int?;
      }
      await _loadHostels();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _refreshOfflineCount() async {
    final cnt = await RoomSyncService.instance.getPendingCount();
    if (mounted) setState(() => _pendingOfflineCount = cnt);
  }

  Future<void> _loadHostels() async {
    final hostels = await RoomAttendanceApiService.getHostels(campusId: _selectedCampusId);
    _hostels = hostels;
    if (_selectedHostel == null && hostels.isNotEmpty) {
      final enabled = hostels.firstWhere(
        (h) => h['room_attendance_enabled'] == true,
        orElse: () => hostels.first,
      );
      if (enabled['room_attendance_enabled'] == true) {
        await _selectHostel(enabled);
      }
    }
  }

  Future<void> _selectHostel(Map<String, dynamic> hostel) async {
    if (hostel['room_attendance_enabled'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${hostel['hostel_name']} is not configured for Room Attendance yet.')),
      );
      return;
    }
    setState(() {
      _selectedHostel = hostel;
      _selectedFloor = null;
      _selectedRoom = null;
      _rooms = [];
      _roomStudents = [];
      _loading = true;
    });
    try {
      _floors = await RoomAttendanceApiService.getFloors(hostel['id'] as int);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _selectFloor(Map<String, dynamic> floor) async {
    setState(() {
      _selectedFloor = floor;
      _selectedRoom = null;
      _roomStudents = [];
      _loading = true;
    });
    try {
      _rooms = await RoomAttendanceApiService.getRooms(floor['id'] as int);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _selectRoom(Map<String, dynamic> room) async {
    setState(() {
      _selectedRoom = room;
      _loading = true;
    });
    try {
      _roomStudents = await RoomAttendanceApiService.getRoomStudents(room['id'] as int);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _syncNow() async {
    setState(() => _loading = true);
    try {
      final flushRes = await RoomSyncService.instance.flushPendingEvents();
      await SyncService.instance.syncDownStudentsAndTemplates();
      await _refreshOfflineCount();
      if (_selectedRoom != null) {
        await _selectRoom(_selectedRoom!);
      } else if (_selectedFloor != null) {
        await _selectFloor(_selectedFloor!);
      } else if (_selectedHostel != null) {
        await _selectHostel(_selectedHostel!);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Synced (${flushRes['synced']} uploaded, ${SyncService.instance.cachedFaces.length} faces cached)'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sync error: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _startRoomScan() async {
    if (_selectedRoom == null || _selectedFloor == null || _selectedHostel == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RoomAttendanceScanScreen(
          hostel: _selectedHostel!,
          floor: _selectedFloor!,
          room: _selectedRoom!,
        ),
      ),
    );
    await _refreshOfflineCount();
    if (_selectedRoom != null) {
      await _selectRoom(_selectedRoom!);
    }
    if (_selectedFloor != null) {
      _rooms = await RoomAttendanceApiService.getRooms(_selectedFloor!['id'] as int);
      if (mounted) setState(() {});
    }
    if (_selectedHostel != null) {
      _floors = await RoomAttendanceApiService.getFloors(_selectedHostel!['id'] as int);
      if (mounted) setState(() {});
    }
  }

  Future<void> _logout() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const RoomLoginScreen()));
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Completed':
        return Colors.green;
      case 'In Progress':
        return Colors.blue;
      case 'Needs Review':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Hostel Room Attendance', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            Text('Warden: $_wardenName', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        actions: [
          if (_pendingOfflineCount > 0)
            Chip(
              backgroundColor: Colors.orange.shade100,
              label: Text('Pending: $_pendingOfflineCount', style: TextStyle(color: Colors.orange.shade900, fontSize: 11)),
            ),
          IconButton(icon: const Icon(Icons.sync), tooltip: 'Sync Templates & Queue', onPressed: _syncNow),
          IconButton(icon: const Icon(Icons.logout), tooltip: 'Logout', onPressed: _logout),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, style: const TextStyle(color: Colors.red)),
                        const SizedBox(height: 12),
                        ElevatedButton(onPressed: _initData, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _initData,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // STEP 2 & 3: Campus + Hostel selector
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('1. Campus & Hostel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                              const SizedBox(height: 10),
                              DropdownButtonFormField<int>(
                                initialValue: _selectedCampusId,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Campus',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                                items: _campuses
                                    .map((c) => DropdownMenuItem<int>(
                                          value: c['id'] as int,
                                          child: Text(
                                            '${c['campus_code']} – ${c['campus_name']}',
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                          ),
                                        ))
                                    .toList(),
                                onChanged: (val) async {
                                  setState(() {
                                    _selectedCampusId = val;
                                    _selectedHostel = null;
                                    _selectedFloor = null;
                                    _selectedRoom = null;
                                  });
                                  await _loadHostels();
                                  if (mounted) setState(() {});
                                },
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _hostels.map((h) {
                                  final enabled = h['room_attendance_enabled'] == true;
                                  final selected = _selectedHostel?['id'] == h['id'];
                                  return ChoiceChip(
                                    label: Text(enabled ? h['hostel_name'] : '${h['hostel_name']} (Not Configured)'),
                                    selected: selected,
                                    onSelected: (_) => _selectHostel(h),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // STEP 4: Floor Dashboard Cards
                      if (_selectedHostel != null && _selectedFloor == null) ...[
                        Text(
                          '2. ${_selectedHostel!['hostel_name']} Floors',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        ..._floors.map((f) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              onTap: () => _selectFloor(f),
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFFE0E7FF),
                                child: Text('${f['room_series_prefix']}xx',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
                              ),
                              title: Text('${f['floor_name']} (${f['room_series_prefix']}00 Series)',
                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Wrap(
                                  spacing: 12,
                                  runSpacing: 4,
                                  children: [
                                    Text('Rooms: ${f['total_rooms']}'),
                                    Text('Allocated: ${f['total_allocated_students']}'),
                                    Text('Present: ${f['verified_present']}', style: const TextStyle(color: Colors.green)),
                                    Text('Pending: ${f['not_yet_verified']}'),
                                    if ((f['mismatch_alerts'] as int? ?? 0) > 0)
                                      Text('Mismatches: ${f['mismatch_alerts']}', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('${f['completion_percentage']}%',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E3A8A))),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],

                      // STEP 5: Room Grid for Selected Floor
                      if (_selectedFloor != null && _selectedRoom == null) ...[
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: () => setState(() {
                                _selectedFloor = null;
                                _rooms = [];
                              }),
                              icon: const Icon(Icons.arrow_back),
                              label: const Text('All Floors'),
                            ),
                            Expanded(
                              child: Text(
                                '${_selectedHostel!['hostel_name']} – ${_selectedFloor!['floor_name']}',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 1.35,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                          itemCount: _rooms.length,
                          itemBuilder: (_, i) {
                            final rm = _rooms[i];
                            final status = (rm['session_status'] ?? 'Not Started').toString();
                            final col = _statusColor(status);
                            return InkWell(
                              onTap: () => _selectRoom(rm),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('Room ${rm['room_number']}',
                                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: col.withValues(alpha: 0.12),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(status, style: TextStyle(fontSize: 10, color: col, fontWeight: FontWeight.w600)),
                                          ),
                                        ],
                                      ),
                                      Text('Assigned: ${rm['assigned_count']} • Present: ${rm['verified_present']}',
                                          style: const TextStyle(fontSize: 12)),
                                      Text(
                                        'Pending: ${rm['not_yet_verified']} • Mismatch: ${rm['mismatch_count']}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: (rm['mismatch_count'] as int? ?? 0) > 0 ? Colors.orange.shade800 : Colors.grey.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],

                      // STEP 6: Room Detail + Assigned Students + Start Room Attendance
                      if (_selectedRoom != null) ...[
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: () => setState(() {
                                _selectedRoom = null;
                                _roomStudents = [];
                              }),
                              icon: const Icon(Icons.arrow_back),
                              label: const Text('All Rooms'),
                            ),
                            Expanded(
                              child: Text(
                                '${_selectedHostel!['hostel_name']} • ${_selectedFloor!['floor_name']} • Room ${_selectedRoom!['room_number']}',
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 50,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF16A34A),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: _startRoomScan,
                            icon: const Icon(Icons.camera_rear),
                            label: const Text('START ROOM ATTENDANCE (REAR CAMERA)', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('Assigned Students (${_roomStudents.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        if (_roomStudents.isEmpty)
                          const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No students assigned to this room.')))
                        else
                          ..._roomStudents.map((st) {
                            final stStatus = (st['attendance_status'] ?? 'NOT_YET_VERIFIED').toString();
                            final isPresent = stStatus == 'PRESENT_CORRECT_ROOM' || stStatus == 'MANUAL_VERIFIED';
                            return Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isPresent ? Colors.green.shade100 : Colors.grey.shade200,
                                  child: Icon(isPresent ? Icons.check_circle : Icons.person_outline,
                                      color: isPresent ? Colors.green.shade800 : Colors.grey.shade700),
                                ),
                                title: Text(st['name'] ?? ''),
                                subtitle: Text('${st['student_id'] ?? ''} • Roll: ${st['roll_number'] ?? ''}'),
                                trailing: Text(
                                  isPresent ? 'Present' : 'Pending',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isPresent ? Colors.green.shade800 : Colors.orange.shade800,
                                  ),
                                ),
                              ),
                            );
                          }),
                      ],
                    ],
                  ),
                ),
    );
  }
}
