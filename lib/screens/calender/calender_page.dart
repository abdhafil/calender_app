import 'package:calender_app/screens/calender/dialogs/apply_leave_dialog.dart';
import 'package:calender_app/screens/calender/dialogs/assign_task_dialog.dart';
import 'package:calender_app/screens/calender/dialogs/assigned_tasks_dialog.dart';
import 'package:calender_app/screens/timesheet/dialog/timesheet_dialog.dart';
import 'package:calender_app/services/calender_services.dart';
import 'package:calender_app/services/timesheet_service.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class CalenderPage extends StatefulWidget {
  const CalenderPage({super.key});

  @override
  State<CalenderPage> createState() => _CalenderPageState();
}

class _CalenderPageState extends State<CalenderPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  bool isClockedIn = false;

  Map<DateTime, List<Map<String, dynamic>>> attendanceStatus = {};
  List<dynamic> timesheetData = [];

  bool isLoading = false;
  bool isLoadingTimesheet = false;
  DateTime selectedDate = DateTime.now();

  final CalenderServices _calendarService = CalenderServices();
  final TimesheetService _timesheetService = TimesheetService();

  @override
  void initState() {
    super.initState();
    _fetchDataForDate(_focusedDay);
  }

  void _addStatus(DateTime date, Map<String, dynamic> data) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (!attendanceStatus.containsKey(normalized)) {
      attendanceStatus[normalized] = [];
    }
    attendanceStatus[normalized]!.add(data);
  }

  Future<void> fetchTimesheetData() async {
    setState(() => isLoadingTimesheet = true);
    final data = await _timesheetService.fetchTimesheetData(selectedDate);
    setState(() {
      timesheetData = data;
      isLoadingTimesheet = false;
    });
  }

  Future<void> _fetchAssignedTasksForDay(DateTime date) async {
    final tasks = await _calendarService.fetchAssignedTask(date);

    if (tasks != null && tasks.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AssignedTasksDialog(
          selectedDate: date,
          timesheetData: timesheetData,
          tasks: tasks,
        ),
      );
    }
  }

  Future<void> _fetchDataForDate(DateTime date) async {
    setState(() => isLoading = true);

    final data = await _calendarService.fetchCalender(date);

    attendanceStatus.clear();

    if (data != null &&
        data.containsKey('presentDays') &&
        data.containsKey('absentDays')) {
      for (var e in data['presentDays']) {
        final start = DateTime.parse(e['startDate']);
        final end = DateTime.parse(e['endDate']);
        for (int i = 0; i <= end.difference(start).inDays; i++) {
          _addStatus(start.add(Duration(days: i)), {"Type": "Present"});
        }
      }

      for (var e in data['absentDays'] ?? []) {
        final start = DateTime.parse(e['startDate']);
        final end = DateTime.parse(e['endDate']);
        for (int i = 0; i <= end.difference(start).inDays; i++) {
          _addStatus(start.add(Duration(days: i)), {
            "Type": "Absent",
            "Start Date": e["startDate"],
            "End Date": e["endDate"] ?? "Absent",
          });
        }
      }

      for (var e in data['publicHolidays'] ?? []) {
        final start = DateTime.parse(e['startDate']);
        final end = DateTime.parse(e['endDate']);
        for (int i = 0; i <= end.difference(start).inDays; i++) {
          _addStatus(start.add(Duration(days: i)), {
            "Type": "Holiday",
            "Description": e["description"] ?? "Holiday",
          });
        }
      }

      for (var e in data['leaveRequests'] ?? []) {
        final start = DateTime.parse(e['startDate']);
        final end = DateTime.parse(e['endDate']);
        for (int i = 0; i <= end.difference(start).inDays; i++) {
          _addStatus(start.add(Duration(days: i)), {
            "Type": "Applied Leave",
            "Leave Type": e["leaveType"],
            "Reason": e["reason"],
            "Status": e["approvalStatus"] ?? "Applied",
          });
        }
      }

      for (var e in data['assignedTasks'] ?? []) {
        final start = DateTime.parse(e['startDate']);
        final end = DateTime.parse(e['endDate']);
        for (int i = 0; i <= end.difference(start).inDays; i++) {
          _addStatus(start.add(Duration(days: i)), {"Type": "assignedTasks"});
        }
      }
    }

    setState(() {
      isLoading = false;
    });
  }

  DateTime _normalize(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            // Header card
            Container(
              height: 85,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(9.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(Icons.person, size: 45, color: Colors.blue),
                    const SizedBox(width: 5),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Aiswarya Krishna',
                          style: TextStyle(fontSize: 15),
                        ),
                        Text('SA21917 - Developer'),
                      ],
                    ),
                    const Spacer(),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isClockedIn
                            ? Colors.red
                            : Colors.green,
                      ),
                      onPressed: () {
                        setState(() {
                          isClockedIn = !isClockedIn;
                        });
                      },
                      child: Text(
                        isClockedIn ? 'Clock Out' : 'Clock In',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Today Button
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _focusedDay = DateTime.now();
                      _selectedDay = DateTime.now();
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                  ),
                  child: const Text('Today'),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Calendar
            Expanded(
              child: TableCalendar(
                rowHeight: 70,
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                  _fetchDataForDate(focusedDay);
                },
                calendarFormat: CalendarFormat.month,
                startingDayOfWeek: StartingDayOfWeek.monday,
                onDaySelected: (selected, focused) {
                  setState(() {
                    _selectedDay = selected;
                    _focusedDay = focused;
                  });
                  showDialog(
                    context: context,
                    builder: (context) =>
                        TimesheetDialog(selectedDate: selected),
                  );
                },

                // ✅ Removed highlight for today completely
                calendarStyle: const CalendarStyle(
                  isTodayHighlighted: false,
                  defaultTextStyle: TextStyle(
                    fontSize: 18,
                    color: Colors.black,
                  ),
                  weekendTextStyle: TextStyle(
                    fontSize: 18,
                    color: Colors.redAccent,
                  ),
                  outsideDaysVisible: false,
                  selectedDecoration: BoxDecoration(
                    color: Colors.blueAccent,
                    shape: BoxShape.circle,
                  ),
                ),

                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                ),

                // Calendar cell custom builder
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (context, day, focusedDay) {
                    final normalizedDay = _normalize(day);
                    final dayData = attendanceStatus[normalizedDay] ?? [];

                    Color? cornerColor;
                    bool hasAssignedTasks = false;

                    if (dayData.any((e) => e["Type"] == "Present"))
                      cornerColor = Colors.green;
                    else if (dayData.any((e) => e["Type"] == "Absent") &&
                        !day.isAfter(DateTime.now()))
                      cornerColor = Colors.red;
                    else if (dayData.any((e) => e["Type"] == "Holiday"))
                      cornerColor = Colors.orange;
                    else if (dayData.any((e) => e["Type"] == "Applied Leave"))
                      cornerColor = Colors.blue;

                    if (dayData.any((e) => e["Type"] == "assignedTasks"))
                      hasAssignedTasks = true;

                    return Container(
                      margin: const EdgeInsets.all(3.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Text(
                              '${day.day}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (cornerColor != null)
                            Positioned(
                              right: 4,
                              top: 4,
                              child: GestureDetector(
                                onTap: () {
                                  if (dayData.isNotEmpty) {
                                    showDialog(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text('Attendance Details'),
                                        content: SingleChildScrollView(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: dayData.map((entry) {
                                              return Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Divider(),
                                                  ...entry.entries.map((e) {
                                                    return Padding(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            vertical: 4,
                                                          ),
                                                      child: Row(
                                                        children: [
                                                          Expanded(
                                                            flex: 3,
                                                            child: Text(
                                                              e.key,
                                                              style: const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                color: Colors
                                                                    .black87,
                                                              ),
                                                            ),
                                                          ),
                                                          Expanded(
                                                            flex: 5,
                                                            child: Text(
                                                              e.value
                                                                  .toString(),
                                                              style:
                                                                  const TextStyle(
                                                                    color: Colors
                                                                        .black54,
                                                                  ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  }).toList(),
                                                ],
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context),
                                            child: const Text('OK'),
                                          ),
                                        ],
                                      ),
                                    );
                                  }
                                },
                                child: CustomPaint(
                                  size: const Size(12, 13),
                                  painter: TrianglePainter(color: cornerColor),
                                ),
                              ),
                            ),
                          if (hasAssignedTasks)
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 4,
                              child: GestureDetector(
                                onTap: () => _fetchAssignedTasksForDay(day),
                                child: const Icon(
                                  Icons.task,
                                  size: 15,
                                  color: Colors.blue,
                                ),
                              ),
                            ),
                          Positioned(
                            left: 0,
                            bottom: 4,
                            child: Builder(
                              builder: (context) {
                                final DateTime today = DateTime.now();
                                final DateTime normalizedToday = DateTime(
                                  today.year,
                                  today.month,
                                  today.day,
                                );
                                final DateTime normalizedDay = DateTime(
                                  day.year,
                                  day.month,
                                  day.day,
                                );

                                if (normalizedDay.isBefore(normalizedToday)) {
                                  return const SizedBox.shrink();
                                }

                                return GestureDetector(
                                  onTapDown: (TapDownDetails details) async {
                                    final selected = await showMenu<String>(
                                      context: context,
                                      position: RelativeRect.fromLTRB(
                                        details.globalPosition.dx,
                                        details.globalPosition.dy,
                                        0,
                                        0,
                                      ),
                                      items: [
                                        const PopupMenuItem(
                                          value: 'applyleave',
                                          child: Text('Apply Leave'),
                                        ),
                                        const PopupMenuItem(
                                          value: 'assigntask',
                                          child: Text('Assign Task'),
                                        ),
                                      ],
                                    );

                                    if (selected != null) {
                                      if (selected == 'applyleave') {
                                        final result = await showDialog<bool>(
                                          context: context,
                                          builder: (context) =>
                                              ApplyLeaveDialog(
                                                selectedDate: day,
                                              ),
                                        );
                                        if (result == true) {
                                          _fetchDataForDate(_focusedDay);
                                        }
                                      } else if (selected == 'assigntask') {
                                        final result = await showDialog<bool>(
                                          context: context,
                                          builder: (context) =>
                                              AssignTaskDialog(
                                                selectedDate: day,
                                              ),
                                        );
                                        if (result == true) {
                                          _fetchDataForDate(_focusedDay);
                                        }
                                      }
                                    }
                                  },
                                  child: const Icon(
                                    Icons.more_vert,
                                    size: 20,
                                    color: Colors.grey,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TrianglePainter extends CustomPainter {
  final Color color;
  TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
