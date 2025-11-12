// import 'package:calender_app/services/timesheet_service.dart';
// import 'package:flutter/material.dart';

// class AddTimesheet extends StatefulWidget {
//   // const AddTimesheet({super.key});
//   final Map<String, dynamic>? existingTimesheet;

//   const AddTimesheet({super.key, this.existingTimesheet});
//   @override
//   State<AddTimesheet> createState() => _AddTimesheetState();
// }

// class _AddTimesheetState extends State<AddTimesheet> {
//   List<dynamic> timesheetData = [];
//   List<Map<String, dynamic>> taskOptions = [];
//   bool isloading = true;
//   DateTime selectedDate = DateTime.now();
//   final TimesheetService _timesheetService = TimesheetService();
//   String? taskType;
//   int? selectedTaskId;
//   bool isChecked = false;
//   TimeOfDay? startTime;
//   TimeOfDay? endTime;
//   List<String> taskTypes = ['JOB', 'INQUIRY', 'LEAD', 'OTHER'];
//   final TextEditingController jobNoController = TextEditingController();
//   final TextEditingController inquiryNoController = TextEditingController();
//   final TextEditingController leadNoController = TextEditingController();
//   final TextEditingController subTaskController = TextEditingController();
//   final TextEditingController descriptionController = TextEditingController();
//   final TextEditingController hoursController = TextEditingController();
//   final TextEditingController minutesController = TextEditingController();
//   final TextEditingController remarksContoller = TextEditingController();
//   // @override
//   // void initState() {
//   //   super.initState();
//   //   fetchTimesheetData();
//   //   loadTaskOptions();
//   // }
//   @override
//   void initState() {
//     super.initState();
//     fetchTimesheetData();
//     loadTaskOptions();

//     // Prefill if editing
//     if (widget.existingTimesheet != null) {
//       final t = widget.existingTimesheet!;
//       selectedDate = DateTime.parse(t['date']);
//       taskType = t['taskType'];
//       subTaskController.text = t['subTask'] ?? '';
//       descriptionController.text = t['description'] ?? '';
//       hoursController.text = t['hours']?.toString() ?? '';
//       minutesController.text = t['minutes']?.toString() ?? '';
//       jobNoController.text = t['jobNumber'] ?? '';
//       inquiryNoController.text = t['inquiryNumber'] ?? '';
//       leadNoController.text = t['leadNumber'] ?? '';
//       isChecked = t['status'] == 1;
//     }
//   }

//   // Load available tasks from API
//   Future<void> loadTaskOptions() async {
//     final tasks = await _timesheetService.fetchTaskOptions();
//     setState(() {
//       taskOptions = tasks;
//     });
//     // print("Loaded tasks: $taskOptions");
//   }

//   Future<void> _pickDate() async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: selectedDate,
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//     if (picked != null && picked != selectedDate) {
//       setState(() {
//         selectedDate = picked;
//         isloading = true;
//       });
//       await fetchTimesheetData();
//     }
//   }

//   Future<void> fetchTimesheetData() async {
//     setState(() => isloading = true);
//     final data = await _timesheetService.fetchTimesheetData(selectedDate);
//     setState(() {
//       timesheetData = data;
//       isloading = false;
//     });
//     print('timesheetdata=$timesheetData');
//   }

//   Future<void> addTimesheet({
//     required DateTime date,
//     required String taskType,
//     required int taskId,
//     required String subTask,
//     required int hours,
//     required int minutes,
//     required bool isCompleted,
//     required String description,
//     required String remarks,
//     String jobNo = '',
//     String inquiryNo = '',
//     String leadNo = '',
//   }) async {
//     bool success = await _timesheetService.addTimesheet(
//       date: date,
//       description: description,
//       taskType: taskType,
//       taskId: taskId,
//       subTask: subTask,
//       hours: hours,
//       minutes: minutes,
//       isCompleted: isCompleted,
//       jobNo: jobNo,
//       inquiryNo: inquiryNo,
//       leadNo: leadNo,
//       remarks: remarks,
//     );
//     if (success) {
//       await fetchTimesheetData();
//       Navigator.pop(context, true);
//     } else {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text("Failed to add timesheet")));
//     }
//   }

//   void _calculateDuration() {
//     if (startTime == null || endTime == null) return;
//     final start = Duration(hours: startTime!.hour, minutes: startTime!.minute);
//     final end = Duration(hours: endTime!.hour, minutes: endTime!.minute);
//     final diff = end - start;
//     if (diff.isNegative) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("End time must be after start time")),
//       );
//       return;
//     }
//     setState(() {
//       hoursController.text = diff.inHours.toString();
//       minutesController.text = (diff.inMinutes.remainder(60)).toString();
//     });
//   }

//   Future<void> _selectStartTime() async {
//     final picked = await showTimePicker(
//       context: context,
//       initialTime: startTime ?? TimeOfDay.now(),
//     );
//     if (picked != null) {
//       setState(() {
//         startTime = picked;
//         if (endTime != null) _calculateDuration();
//       });
//     }
//   }

//   Future<void> _selectEndTime() async {
//     final picked = await showTimePicker(
//       context: context,
//       initialTime: endTime ?? TimeOfDay.now(),
//     );
//     if (picked != null) {
//       setState(() {
//         endTime = picked;
//         if (startTime != null) _calculateDuration();
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Center(
//               child: Text(
//                 "Add Task to Timesheet",
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//             ),
//             const SizedBox(height: 20),
//             // Date Picker
//             ElevatedButton.icon(
//               onPressed: () async {
//                 final picked = await showDatePicker(
//                   context: context,
//                   initialDate: selectedDate,
//                   firstDate: DateTime(2000),
//                   lastDate: DateTime(2100),
//                 );
//                 if (picked != null) setState(() => selectedDate = picked);
//               },
//               icon: const Icon(Icons.calendar_today),
//               label: Text("${selectedDate.toLocal()}".split(' ')[0]),
//             ),
//             const SizedBox(height: 20),
//             // Task Type
//             DropdownButtonFormField<String>(
//               decoration: const InputDecoration(
//                 labelText: 'Task Type',
//                 border: OutlineInputBorder(),
//               ),
//               value: taskType,
//               items: taskTypes
//                   .map((e) => DropdownMenuItem(value: e, child: Text(e)))
//                   .toList(),
//               onChanged: (val) => setState(() => taskType = val),
//             ),
//             const SizedBox(height: 20), // Conditional Fields
//             if (taskType == 'JOB')
//               TextField(
//                 controller: jobNoController,
//                 decoration: const InputDecoration(
//                   labelText: 'Job No',
//                   border: OutlineInputBorder(),
//                 ),
//               )
//             else if (taskType == 'INQUIRY')
//               TextField(
//                 controller: inquiryNoController,
//                 decoration: const InputDecoration(
//                   labelText: 'Inquiry No',
//                   border: OutlineInputBorder(),
//                 ),
//               )
//             else if (taskType == 'LEAD')
//               TextField(
//                 controller: leadNoController,
//                 decoration: const InputDecoration(
//                   labelText: 'Lead No',
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//             const SizedBox(height: 20),
//             // Task Dropdown
//             LayoutBuilder(
//               builder: (context, constraints) {
//                 return DropdownButtonFormField<int>(
//                   decoration: const InputDecoration(
//                     labelText: 'Select Task',
//                     border: OutlineInputBorder(),
//                   ),
//                   value: selectedTaskId,
//                   isExpanded: true,
//                   menuMaxHeight: 300,
//                   items: taskOptions
//                       .map(
//                         (task) => DropdownMenuItem<int>(
//                           value: task['id'],
//                           child: Text(task['task_name']),
//                         ),
//                       )
//                       .toList(),
//                   onChanged: (val) => setState(() => selectedTaskId = val),
//                   validator: (val) =>
//                       val == null ? 'Please select a task' : null,
//                 );
//               },
//             ),
//             const SizedBox(height: 20),
//             // SubTask Field
//             TextField(
//               controller: remarksContoller,
//               decoration: const InputDecoration(
//                 labelText: 'Rmarks',
//                 border: OutlineInputBorder(),
//               ),
//               minLines: 1,
//               maxLines: null,
//             ),
//             const SizedBox(height: 20),
//             TextField(
//               controller: descriptionController,
//               decoration: const InputDecoration(
//                 labelText: 'Sub Task',
//                 border: OutlineInputBorder(),
//               ),
//               minLines: 3,
//               maxLines: null,
//             ),
//             const SizedBox(height: 20),
//             TextField(
//               controller: descriptionController,
//               decoration: const InputDecoration(
//                 labelText: 'Description',
//                 border: OutlineInputBorder(),
//               ),
//               minLines: 3,
//               maxLines: null,
//             ),
//             const SizedBox(height: 20),
//             // Time Pickers
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 ElevatedButton.icon(
//                   onPressed: _selectStartTime,
//                   icon: const Icon(Icons.access_time),
//                   label: Text(
//                     startTime == null
//                         ? "Start Time"
//                         : "Start: ${startTime!.format(context)}",
//                   ),
//                 ),
//                 ElevatedButton.icon(
//                   onPressed: _selectEndTime,
//                   icon: const Icon(Icons.timelapse),
//                   label: Text(
//                     endTime == null
//                         ? "End Time"
//                         : "End: ${endTime!.format(context)}",
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),
//             // Hours & Minutes
//             Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: hoursController,
//                     decoration: const InputDecoration(
//                       labelText: 'Hours',
//                       border: OutlineInputBorder(),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: TextField(
//                     controller: minutesController,
//                     decoration: const InputDecoration(
//                       labelText: 'Minutes',
//                       border: OutlineInputBorder(),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),
//             // Completed Checkbox
//             CheckboxListTile(
//               title: const Text("Task Completed"),
//               value: isChecked,
//               onChanged: (val) => setState(() => isChecked = val!),
//               controlAffinity: ListTileControlAffinity.leading,
//             ),
//             const SizedBox(height: 20),
//             // Action Buttons
//             Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: const Text("Cancel"),
//                 ),
//                 const SizedBox(width: 10),
//                 // ElevatedButton(
//                 //   onPressed: () async {
//                 //     if (taskType == null || selectedTaskId == null) {
//                 //       ScaffoldMessenger.of(context).showSnackBar(
//                 //         const SnackBar(
//                 //           content: Text("Please fill all required fields."),
//                 //         ),
//                 //       );
//                 //       return;
//                 //     }
//                 //     final int hours = int.tryParse(hoursController.text) ?? 0;
//                 //     final int minutes =
//                 //         int.tryParse(minutesController.text) ?? 0;
//                 //     await addTimesheet(
//                 //       date: selectedDate,
//                 //       description: descriptionController.text,
//                 //       taskType: taskType!,
//                 //       taskId: selectedTaskId!,
//                 //       subTask: subTaskController.text,
//                 //       hours: hours,
//                 //       minutes: minutes,
//                 //       isCompleted: isChecked,
//                 //       jobNo: jobNoController.text,
//                 //       inquiryNo: inquiryNoController.text,
//                 //       leadNo: leadNoController.text,
//                 //     );
//                 //   },
//                 //   child: const Text("Save"),
//                 // ),
//                 ElevatedButton(
//                   onPressed: () async {
//                     if (taskType == null || selectedTaskId == null) {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                           content: Text("Please fill all required fields."),
//                         ),
//                       );
//                       return;
//                     }

//                     final int hours = int.tryParse(hoursController.text) ?? 0;
//                     final int minutes =
//                         int.tryParse(minutesController.text) ?? 0;

//                     bool success;

//                     if (widget.existingTimesheet != null) {
//                       // UPDATE
//                       success = await _timesheetService.updateTimesheet(
//                         timeSheetId: widget.existingTimesheet!['timeSheetId'],
//                         date: selectedDate,
//                         taskType: taskType!,
//                         taskId: selectedTaskId!,
//                         subTask: subTaskController.text,
//                         hours: hours,
//                         minutes: minutes,
//                         isCompleted: isChecked,
//                         description: descriptionController.text,
//                         jobNo: jobNoController.text,
//                         inquiryNo: inquiryNoController.text,
//                         leadNo: leadNoController.text,
//                         remarks: remarksContoller.text,
//                       );
//                     } else {
//                       // ADD NEW
//                       success = await _timesheetService.addTimesheet(
//                         date: selectedDate,
//                         description: descriptionController.text,
//                         taskType: taskType!,
//                         taskId: selectedTaskId!,
//                         subTask: subTaskController.text,
//                         hours: hours,
//                         minutes: minutes,
//                         isCompleted: isChecked,
//                         jobNo: jobNoController.text,
//                         inquiryNo: inquiryNoController.text,
//                         leadNo: leadNoController.text,
//                         remarks: remarksContoller.text,
//                       );
//                     }

//                     if (success) {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(
//                           content: Text(
//                             widget.existingTimesheet != null
//                                 ? "Timesheet updated successfully!"
//                                 : "Timesheet added successfully!",
//                           ),
//                         ),
//                       );
//                       Navigator.pop(context, true);
//                     } else {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                           content: Text("Operation failed. Try again."),
//                         ),
//                       );
//                     }
//                   },
//                   child: const Text("Save"),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:calender_app/services/timesheet_service.dart';
import 'package:flutter/material.dart';

class AddTimesheet extends StatefulWidget {
  final Map<String, dynamic>? existingTimesheet;

  const AddTimesheet({super.key, this.existingTimesheet});

  @override
  State<AddTimesheet> createState() => _AddTimesheetState();
}

class _AddTimesheetState extends State<AddTimesheet> {
  List<dynamic> timesheetData = [];
  List<Map<String, dynamic>> taskOptions = [];
  bool isloading = true;
  DateTime selectedDate = DateTime.now();
  final TimesheetService _timesheetService = TimesheetService();

  String? taskType;
  int? selectedTaskId;
  bool isChecked = false;
  TimeOfDay? startTime;
  TimeOfDay? endTime;

  List<String> taskTypes = ['JOB', 'INQUIRY', 'LEAD', 'OTHER'];

  // Controllers
  final TextEditingController jobNoController = TextEditingController();
  final TextEditingController inquiryNoController = TextEditingController();
  final TextEditingController leadNoController = TextEditingController();
  final TextEditingController subTaskController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController hoursController = TextEditingController();
  final TextEditingController minutesController = TextEditingController();
  final TextEditingController remarksContoller = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchTimesheetData();
    loadTaskOptions();

    // ✅ Prefill fields when editing an assigned or existing timesheet
    if (widget.existingTimesheet != null) {
      final t = widget.existingTimesheet!;
      selectedDate = DateTime.parse(t['date']);
      taskType = t['taskType'];
      selectedTaskId = t['task_id']; // from assigned API
      jobNoController.text = t['jobNumber'] ?? '';
      inquiryNoController.text = t['inquiryNumber'] ?? '';
      leadNoController.text = t['leadNumber'] ?? '';
      remarksContoller.text = t['remarks'] ?? '';
      descriptionController.text = t['description'] ?? '';
      subTaskController.text = t['subTask'] ?? '';
      isChecked = t['status'] == 1 || false;
    }
  }

  // 🔹 Load available task options from API
  Future<void> loadTaskOptions() async {
    final tasks = await _timesheetService.fetchTaskOptions();
    setState(() {
      taskOptions = tasks;
    });
  }

  // 🔹 Fetch timesheet data for date
  Future<void> fetchTimesheetData() async {
    setState(() => isloading = true);
    final data = await _timesheetService.fetchTimesheetData(selectedDate);
    setState(() {
      timesheetData = data;
      isloading = false;
    });
  }

  // 🔹 Pick date
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        isloading = true;
      });
      await fetchTimesheetData();
    }
  }

  // 🔹 Time pickers
  Future<void> _selectStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: startTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        startTime = picked;
        if (endTime != null) _calculateDuration();
      });
    }
  }

  Future<void> _selectEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: endTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        endTime = picked;
        if (startTime != null) _calculateDuration();
      });
    }
  }

  void _calculateDuration() {
    if (startTime == null || endTime == null) return;
    final start = Duration(hours: startTime!.hour, minutes: startTime!.minute);
    final end = Duration(hours: endTime!.hour, minutes: endTime!.minute);
    final diff = end - start;

    if (diff.isNegative) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("End time must be after start time")),
      );
      return;
    }

    setState(() {
      hoursController.text = diff.inHours.toString();
      minutesController.text = (diff.inMinutes.remainder(60)).toString();
    });
  }

  // 🔹 Save or Update
  Future<void> _saveTimesheet() async {
    if (taskType == null || selectedTaskId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields.")),
      );
      return;
    }

    final int hours = int.tryParse(hoursController.text) ?? 0;
    final int minutes = int.tryParse(minutesController.text) ?? 0;

    bool success;

    if (widget.existingTimesheet != null) {
      // UPDATE existing timesheet
      success = await _timesheetService.updateTimesheet(
        timeSheetId: widget.existingTimesheet!['time_sheet_id'],
        date: selectedDate,
        taskType: taskType!,
        taskId: selectedTaskId!,
        subTask: subTaskController.text,
        hours: hours,
        minutes: minutes,
        isCompleted: isChecked,
        description: descriptionController.text,
        jobNo: jobNoController.text,
        inquiryNo: inquiryNoController.text,
        leadNo: leadNoController.text,
        remarks: remarksContoller.text,
      );
    } else {
      // ADD new timesheet
      success = await _timesheetService.addTimesheet(
        date: selectedDate,
        description: descriptionController.text,
        taskType: taskType!,
        taskId: selectedTaskId!,
        subTask: subTaskController.text,
        hours: hours,
        minutes: minutes,
        isCompleted: isChecked,
        jobNo: jobNoController.text,
        inquiryNo: inquiryNoController.text,
        leadNo: leadNoController.text,
        remarks: remarksContoller.text,
      );
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.existingTimesheet != null
                ? "Timesheet updated successfully!"
                : "Timesheet added successfully!",
          ),
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Operation failed. Try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                "Add Task to Timesheet",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),

            // 🔹 Date Picker
            ElevatedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today),
              label: Text("${selectedDate.toLocal()}".split(' ')[0]),
            ),
            const SizedBox(height: 20),

            // 🔹 Task Type
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Task Type',
                border: OutlineInputBorder(),
              ),
              value: taskType,
              items: taskTypes
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => taskType = val),
            ),
            const SizedBox(height: 20),

            // 🔹 Conditional Fields for Job/Inquiry/Lead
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
            const SizedBox(height: 20),

            // 🔹 Task Dropdown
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
            const SizedBox(height: 20),

            // 🔹 Remarks
            TextField(
              controller: remarksContoller,
              decoration: const InputDecoration(
                labelText: 'Remarks',
                border: OutlineInputBorder(),
              ),
              minLines: 1,
              maxLines: null,
            ),
            const SizedBox(height: 20),

            // 🔹 Description
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              minLines: 3,
              maxLines: null,
            ),
            const SizedBox(height: 20),

            // 🔹 Time Pickers
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  onPressed: _selectStartTime,
                  icon: const Icon(Icons.access_time),
                  label: Text(
                    startTime == null
                        ? "Start Time"
                        : "Start: ${startTime!.format(context)}",
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _selectEndTime,
                  icon: const Icon(Icons.timelapse),
                  label: Text(
                    endTime == null
                        ? "End Time"
                        : "End: ${endTime!.format(context)}",
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 🔹 Hours & Minutes
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: hoursController,
                    decoration: const InputDecoration(
                      labelText: 'Hours',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: minutesController,
                    decoration: const InputDecoration(
                      labelText: 'Minutes',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 🔹 Completed Checkbox
            CheckboxListTile(
              title: const Text("Task Completed"),
              value: isChecked,
              onChanged: (val) => setState(() => isChecked = val!),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 20),

            // 🔹 Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _saveTimesheet,
                  child: const Text("Save"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
