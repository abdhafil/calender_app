import 'package:calender_app/screens/timesheet/add_timesheet.dart';
import 'package:calender_app/services/timesheet_service.dart';
import 'package:flutter/material.dart';

class AssignedTasksDialog extends StatefulWidget {
  final DateTime selectedDate;
  final List<Map<String, dynamic>> tasks;
  final List<dynamic> timesheetData;

  const AssignedTasksDialog({
    super.key,
    required this.selectedDate,
    required this.tasks,
    required this.timesheetData,
  });

  @override
  State<AssignedTasksDialog> createState() => _AssignedTasksDialogState();
}

class _AssignedTasksDialogState extends State<AssignedTasksDialog> {
  final TimesheetService _timesheetService = TimesheetService();

  Color _getTaskTypeColor(String type) {
    switch (type.toUpperCase()) {
      case 'JOB':
        return Colors.blue;
      case 'LEAD':
        return Colors.purple;
      case 'INQUIRY':
        return Colors.orange;
      case 'OTHER':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getTaskTypeLabel(String type) {
    switch (type.toUpperCase()) {
      case 'JOB':
        return 'Job';
      case 'LEAD':
        return 'Lead';
      case 'INQUIRY':
        return 'Inquiry';
      case 'OTHER':
        return 'Other';
      default:
        return 'Task';
    }
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final bool isToday = _isToday(widget.selectedDate);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 10, 0),
      contentPadding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Assigned Tasks",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "${widget.selectedDate.toLocal().toString().split(' ')[0]}",
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black54),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: widget.tasks.map((task) {
            final taskType =
                task['taskType']?.toString().toUpperCase() ?? 'OTHER';
            final tagColor = _getTaskTypeColor(taskType);

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Task Type Label
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          task['task_name'] ?? 'No Title',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: tagColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getTaskTypeLabel(taskType),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Conditional details
                  if (taskType == 'JOB' && task['jobNumber'] != null)
                    Text(
                      "Job Number: ${task['jobNumber']}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                  if (taskType == 'LEAD' && task['leadNumber'] != null)
                    Text(
                      "Lead Number: ${task['leadNumber']}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                  if (taskType == 'INQUIRY' && task['inquiryNumber'] != null)
                    Text(
                      "Inquiry Number: ${task['inquiryNumber']}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                  if (taskType == 'OTHER' && task['description'] != null)
                    Text(
                      "Description: ${task['description']}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                  if (task['entryType'] != null)
                    Text(
                      "Entry Type: ${task['entryType']}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                  const SizedBox(height: 8),

                  if (task['remarks'] != null &&
                      task['remarks'].toString().isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text("Remarks: ${task['remarks']}"),
                    ),

                  const SizedBox(height: 8),
                  Text("Assigned by: ${task['assignedBy'] ?? '-'}"),
                  Text("Employee: ${task['employee_name'] ?? '-'}"),

                  const SizedBox(height: 10),

                  if (isToday)
                    Align(
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: 200,
                        child: ElevatedButton(
                          onPressed: () async {
                            // Open AddTimesheet with prefilled data
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    AddTimesheet(existingTimesheet: task),
                              ),
                            );

                            // Refresh dialog if timesheet updated
                            if (result == true && mounted) {
                              Navigator.pop(context, true);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Update'),
                        ),
                      ),
                    ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
