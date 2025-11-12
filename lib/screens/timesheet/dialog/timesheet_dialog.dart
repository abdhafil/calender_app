import 'package:calender_app/screens/timesheet/add_timesheet.dart';
import 'package:flutter/material.dart';
import 'package:calender_app/services/timesheet_service.dart';
import 'package:intl/intl.dart';

class TimesheetDialog extends StatefulWidget {
  final DateTime selectedDate;

  const TimesheetDialog({super.key, required this.selectedDate});

  @override
  State<TimesheetDialog> createState() => _TimesheetDialogState();
}

class _TimesheetDialogState extends State<TimesheetDialog> {
  List<dynamic> timesheetData = [];
  List<Map<String, dynamic>> taskOptions = [];
  final TimesheetService _timesheetService = TimesheetService();

  bool isLoading = true;

  bool isTodayOrYesterday(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target = DateTime(date.year, date.month, date.day);

    return target == today || target == yesterday;
  }

  @override
  void initState() {
    super.initState();
    fetchTimesheetData();
  }

  Future<void> fetchTimesheetData() async {
    try {
      final data = await _timesheetService.fetchTimesheetData(
        widget.selectedDate,
      );
      setState(() {
        timesheetData = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  String getTaskName(int? taskId) {
    if (taskId == null) return '';
    final task = taskOptions.firstWhere(
      (t) => t['id'] == taskId,
      orElse: () => {'task_name': 'Unknown Task'},
    );
    return task['task_name'] ?? 'Unknown Task';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(16),
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Timesheet",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : timesheetData.isEmpty
                  ? const Center(child: Text("No data found"))
                  : SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          border: TableBorder.all(
                            color: Colors.grey.shade400,
                            width: 1,
                          ),
                          columnSpacing: 20,
                          headingRowColor: WidgetStateProperty.all(
                            const Color.fromARGB(255, 0, 0, 0),
                          ),
                          headingTextStyle: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          columns: const [
                            DataColumn(label: Text('Date')),
                            DataColumn(label: Text('Task')),
                            DataColumn(label: Text('SubTask')),
                            DataColumn(label: Text('Description')),
                            DataColumn(label: Text('Status')),
                          ],
                          rows: timesheetData.map((item) {
                            String taskName = item['task_id'] != null
                                ? getTaskName(item['task_id'])
                                : item['task'] ?? 'Unknown';

                            return DataRow(
                              cells: [
                                DataCell(
                                  Text(
                                    item['date'] != null
                                        ? DateFormat(
                                            'yyyy-MM-dd',
                                          ).format(DateTime.parse(item['date']))
                                        : '',
                                  ),
                                ),
                                DataCell(Text(taskName)),
                                DataCell(Text(item['subTask'] ?? '-')),
                                DataCell(Text(item['description'] ?? '-')),
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: item['status'] == 1
                                          ? Colors.green
                                          : Colors.orange,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      item['status'] == 1
                                          ? "Completed"
                                          : "In Progress",
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
            ),
            if (isTodayOrYesterday((widget.selectedDate)))
              ElevatedButton(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AddTimesheet()),
                  );
                  if (result == true) {
                    fetchTimesheetData();
                  }
                },
                child: const Text("Add Timesheet"),
              ),
          ],
        ),
      ),
    );
  }
}
