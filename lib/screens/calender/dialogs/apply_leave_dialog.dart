import 'package:calender_app/services/apply_leave_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ApplyLeaveDialog extends StatefulWidget {
  final DateTime selectedDate;
  const ApplyLeaveDialog({super.key, required this.selectedDate});

  @override
  State<ApplyLeaveDialog> createState() => _ApplyLeaveDialogState();
}

class _ApplyLeaveDialogState extends State<ApplyLeaveDialog> {
  final ApplyLeaveService _leaveService = ApplyLeaveService();
  List<Map<String, dynamic>> leaveTypes = [];
  int? selectedLeaveTypeId;

  DateTime? startDate;
  DateTime? endDate;
  bool halfDayStart = false;
  bool halfDayEnd = false;
  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();

  TextEditingController appliedDaysController = TextEditingController();
  String? selectedLeaveType;
  TextEditingController reasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    startDate = widget.selectedDate ?? DateTime.now();
    endDate = widget.selectedDate ?? DateTime.now();

    _loadLeaveTypes();

    startDateController.text = DateFormat('dd-MM-yyyy').format(startDate!);
    // endDateController.text = DateFormat('dd-MM-yyyy').format(endDate!);
    _calculateAppliedDays();
  }

  Future<void> _loadLeaveTypes() async {
    final types = await _leaveService.fetchLeaveTypes();
    setState(() => leaveTypes = types);
  }

  Future<void> pickStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() {
        startDate = date;
        startDateController.text = DateFormat('dd-MM-yyyy').format(date);
        _calculateAppliedDays();
      });
    }
  }

  Future<void> pickEndDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: endDate ?? startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() {
        endDate = date;
        endDateController.text = DateFormat('dd-MM-yyyy').format(date);
        _calculateAppliedDays();
      });
    }
  }

  void _calculateAppliedDays() {
    if (startDate != null && endDate != null) {
      double days = endDate!.difference(startDate!).inDays + 1;
      if (halfDayStart) days -= 0.5;
      if (halfDayEnd) days -= 0.5;
      appliedDaysController.text = days.toString();
    }
  }

  void _submit() async {
    if (startDate == null ||
        endDate == null ||
        selectedLeaveTypeId == null ||
        reasonController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    final success = await _leaveService.applyLeave(
      startDate: startDate!,
      endDate: endDate!,
      isStartDateHalfDay: halfDayStart,
      isEndDateHalfDay: halfDayEnd,
      appliedDays: double.tryParse(appliedDaysController.text) ?? 0,
      reason: reasonController.text,
      leaveTypeId: selectedLeaveTypeId!,
    );

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Leave applied successfully!")),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to apply leave")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.9,
      height: MediaQuery.of(context).size.height * 0.8,
      child: AlertDialog(
        title: const Text(
          'Apply for Leave',
          style: TextStyle(color: Colors.blue),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Start Date
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: startDateController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'Start Date ',
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      onTap: pickStartDate,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    children: [
                      const Text('Half Day'),
                      Checkbox(
                        value: halfDayStart,
                        onChanged: (val) {
                          setState(() {
                            halfDayStart = val!;
                            _calculateAppliedDays();
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // End Date
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: endDateController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'End Date ',
                        suffixIcon: const Icon(Icons.calendar_today),
                      ),
                      onTap: pickEndDate,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    children: [
                      const Text('Half Day'),
                      Checkbox(
                        value: halfDayEnd,
                        onChanged: (val) {
                          setState(() {
                            halfDayEnd = val!;
                            _calculateAppliedDays();
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Applied Days
              TextFormField(
                controller: appliedDaysController,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Applied Days'),
              ),
              const SizedBox(height: 10),
              // Leave Type
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(
                  labelText: "Leave Type",
                  border: OutlineInputBorder(),
                ),
                value: selectedLeaveTypeId,
                items: leaveTypes.map((type) {
                  return DropdownMenuItem<int>(
                    value: type['id'],
                    child: Text(type['leave_type']),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    selectedLeaveTypeId = val;
                  });
                },
              ),
              const SizedBox(height: 10),
              // Reason
              TextFormField(
                controller: reasonController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Reason ',
                  hintText: 'Enter reason for leave',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _submit,
            style: TextButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(40),
            ),
            child: const Text('Submit Leave Application'),
          ),
        ],
      ),
    );
  }
}
