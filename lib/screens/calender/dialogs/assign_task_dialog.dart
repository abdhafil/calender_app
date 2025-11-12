import 'package:calender_app/services/assign_task_services.dart';
import 'package:calender_app/services/timesheet_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AssignTaskDialog extends StatefulWidget {
  final DateTime selectedDate;
  const AssignTaskDialog({super.key, required this.selectedDate});

  @override
  State<AssignTaskDialog> createState() => _AssignTaskDialogState();
}

class _AssignTaskDialogState extends State<AssignTaskDialog> {
  final _formKey = GlobalKey<FormState>();

  int? selectedTaskId;
  DateTime? from_date;
  DateTime? to_date;

  TextEditingController from_dateController = TextEditingController();
  TextEditingController to_dateController = TextEditingController();

  final TextEditingController jobNoController = TextEditingController();
  final TextEditingController inquiryNoController = TextEditingController();
  final TextEditingController leadNoController = TextEditingController();

  DateTime? fromDate;
  DateTime? toDate;
  String? selectedTask;
  String taskType = 'JOB';
  String jobNumber = '';
  String remarks = '';

  List<dynamic> timesheetData = [];
  List<Map<String, dynamic>> taskOptions = [];

  final TimesheetService _timesheetService = TimesheetService();
  final AssignTaskServices _assignTaskService = AssignTaskServices();

  final List<String> tasks = ['Task 1', 'Task 2', 'Task 3'];
  final List<String> taskTypes = ['JOB', 'INQUIRY', 'LEAD', 'OTHER'];

  @override
  void initState() {
    super.initState();
    from_date = widget.selectedDate;
    to_date = widget.selectedDate;
    loadTaskOptions();
    from_dateController.text = DateFormat('dd-MM-yyyy').format(from_date!);
  }

  Future<void> loadTaskOptions() async {
    final tasks = await _timesheetService.fetchTaskOptions();
    setState(() {
      taskOptions = tasks;
    });
    // print("Loaded tasks: $taskOptions");
  }

  Future<void> _selectDate(BuildContext context, bool isFromDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isFromDate) {
          fromDate = picked;
        } else {
          toDate = picked;
        }
      });
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final success = await _assignTaskService.assignTask(
        fromDate: fromDate ?? widget.selectedDate,
        toDate: toDate ?? widget.selectedDate,
        taskId: selectedTaskId!,
        taskType: taskType,
        jobNumber: jobNoController.text,
        leadNumber: leadNoController.text.isEmpty
            ? null
            : leadNoController.text,
        inquiryNumber: inquiryNoController.text.isEmpty
            ? null
            : inquiryNoController.text,
        remarks: remarks,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Task assigned successfully!")),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Failed to assign task")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.all(16),
      title: const Text(
        'Assign Task',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // From Date
              const Text('From Date'),
              InkWell(
                onTap: () => _selectDate(context, true),
                child: InputDecorator(
                  // controller: from_dateController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  child: Text(
                    fromDate == null
                        ? DateFormat('dd-MM-yyyy').format(widget.selectedDate)
                        : DateFormat('dd-MM-yyyy').format(fromDate!),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // To Date
              const Text('To Date *'),
              InkWell(
                onTap: () => _selectDate(context, false),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  child: Text(
                    toDate == null
                        ? DateFormat('dd-MM-yyyy').format(widget.selectedDate)
                        : DateFormat('dd-MM-yyyy').format(fromDate!),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // Task Dropdown
              const Text('Task'),
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(
                  labelText: 'Select Task',
                  border: OutlineInputBorder(),
                ),
                value: selectedTaskId,
                isExpanded: true,
                menuMaxHeight: 300,
                items: taskOptions
                    .map(
                      (task) => DropdownMenuItem<int>(
                        value: task['id'],
                        child: Text(task['task_name']),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setState(() => selectedTaskId = val),
                validator: (val) => val == null ? 'Please select a task' : null,
              ),
              const SizedBox(height: 15),

              // Task Type Dropdown
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Task Type',
                  border: OutlineInputBorder(),
                ),
                value: taskType,
                items: taskTypes
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) => setState(() => taskType = value!),
              ),
              const SizedBox(height: 15),

              // Job Number
              if (taskType == 'JOB')
                TextField(
                  controller: jobNoController,
                  decoration: const InputDecoration(
                    labelText: 'Job No',
                    border: OutlineInputBorder(),
                  ),
                )
              else if (taskType == 'INQUIRY')
                TextField(
                  controller: inquiryNoController,
                  decoration: const InputDecoration(
                    labelText: 'Inquiry No',
                    border: OutlineInputBorder(),
                  ),
                )
              else if (taskType == 'LEAD')
                TextField(
                  controller: leadNoController,
                  decoration: const InputDecoration(
                    labelText: 'Lead No',
                    border: OutlineInputBorder(),
                  ),
                ),
              const SizedBox(height: 15),

              // Remarks
              const Text('Remarks'),
              TextFormField(
                maxLines: 3,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter remarks...',
                ),
                onSaved: (value) => remarks = value ?? '',
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text('Submit'),
        ),
      ],
    );
  }
}
