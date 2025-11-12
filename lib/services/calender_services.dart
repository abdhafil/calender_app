import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalenderServices {
  final String baseUrl = dotenv.env['API_URL']!;

  Future<List<Map<String, dynamic>>?> fetchAssignedTask(DateTime date) async {
    try {
      SharedPreferences prfs = await SharedPreferences.getInstance();
      int? userId = prfs.getInt('userId');
      String? token = prfs.getString('token');

      if (userId == null || token == null) return null;

      final formattedDate =
          "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

      final url = Uri.parse(
        "$baseUrl/leaves/assigned-tasks-calendar/$userId?date=$formattedDate",
      );

      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        if (body["isError"] == false && body["data"] != null) {
          final List<Map<String, dynamic>> tasks =
              List<Map<String, dynamic>>.from(body["data"]);
          return tasks;
        }
      }

      print(" Failed to fetch assigned tasks: ${response.statusCode}");
      return null;
    } catch (e) {
      print("Error fetching assigned tasks: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchCalender(DateTime selectedDate) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int? userId = prefs.getInt('userId');
      String? token = prefs.getString('token');

      if (userId == null || token == null) {
        return null;
      }

      final selectedMonth = DateFormat('MM').format(selectedDate);
      final selectedYear = DateFormat('yyyy').format(selectedDate);
      final url = Uri.parse(
        "$baseUrl/leaves/scheduledDetails/$userId?month=$selectedMonth&year=$selectedYear",
      );

      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);

        final data = decoded["data"] ?? {};
        final attendance = data["attendance"] ?? {};

        final presentDays = (attendance["presentDays"] as List? ?? [])
            .map<Map<String, dynamic>>(
              (e) => {
                "startDate": e["startDate"],
                "endDate": e["endDate"],
                "count": e["count"],
              },
            )
            .toList();

        final absentDays = (attendance["absentDays"] as List? ?? [])
            .map<Map<String, dynamic>>(
              (e) => {"startDate": e["startDate"], "endDate": e["endDate"]},
            )
            .toList();

        final publicHolidays = (data["publicHolidays"] as List? ?? [])
            .map<Map<String, dynamic>>(
              (e) => {
                "name": e["name"],
                "startDate": e["startDate"],
                "endDate": e["endDate"],
                "description": e["description"],
              },
            )
            .toList();

        final leaveRequests = (data["leaveRequests"] as List? ?? [])
            .map<Map<String, dynamic>>(
              (e) => {
                "leaveType": e["leaveType"],
                "employeeName": e["employeeName"],
                "reason": e["reason"],
                "startDate": e["startDate"],
                "endDate": e["endDate"],
                "appliedDays": e["appliedDays"],
                "approvalStatus": e["approvalStatus"],
              },
            )
            .toList();

        final assignedTasks = (attendance["assignedTasks"] as List? ?? [])
            .map<Map<String, dynamic>>(
              (e) => {
                "startDate": e["startDate"],
                "endDate": e["endDate"],
                "count": e["count"],
              },
            )
            .toList();

        return {
          "month": attendance["month"],
          "year": attendance["year"],
          "totalPresent": attendance["totalPresent"],
          "totalAbsent": attendance["totalAbsent"],
          "presentDays": presentDays,
          "absentDays": absentDays,
          "publicHolidays": publicHolidays,
          "assignedTasks": assignedTasks,
          "leaveRequests": leaveRequests,
        };
      }

      print(" Failed with status ${response.statusCode}");
      return null;
    } catch (e) {
      print("Error in fathcing prasentdays:$e");
      return null;
    }
  }
}
