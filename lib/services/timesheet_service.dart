import 'dart:convert';
import 'package:calender_app/services/get_current_location.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class TimesheetService {
  final String baseUrl = dotenv.env['API_URL']!;

  // Fetch timesheet
  Future<List<dynamic>> fetchTimesheetData(DateTime selectedDate) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int? userId = prefs.getInt('userId');
      String? token = prefs.getString('token');

      if (userId == null || token == null) return [];

      final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);
      final url = Uri.parse(
        "$baseUrl/leaves/timesheet-calendar/$userId?date=$formattedDate",
      );

      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData["isError"] == false) {
          print('Fetched timesheet data: ${jsonData["data"]}');
          return jsonData["data"];
        }
      }
      return [];
    } catch (e) {
      print("Exception: $e");
      return [];
    }
  }

  // Fatch task options
  Future<List<Map<String, dynamic>>> fetchTaskOptions() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      if (token == null) return [];

      final url = Uri.parse(
        "$baseUrl/employee-management/time-sheet-tasks-options",
      );
      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data
            .map<Map<String, dynamic>>(
              (e) => {
                "id": int.tryParse(e["id"].toString()) ?? 0,
                "task_name": e["task_name"],
              },
            )
            .toList();
      }
      return [];
    } catch (e) {
      print("Error fetching tasks: $e");
      return [];
    }
  }

  Future<bool> addTimesheet({
    required DateTime date,
    required String taskType,
    required int taskId,
    required String subTask,
    required int hours,
    required int minutes,
    required bool isCompleted,
    required String description,
    required String remarks,
    String jobNo = '',
    String inquiryNo = '',
    String leadNo = '',
  }) async {
    try {
      final position = await GetCurrentLocation().getCurrentLocation();
      final latitude = position.latitude;
      final longitude = position.longitude;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      int? userId = prefs.getInt('userId');
      String? token = prefs.getString('token');

      if (userId == null || token == null) return false;

      final String formattedDate = date.toIso8601String();

      final url = Uri.parse(
        "$baseUrl/employee-management/add-task-to-sheet-mobile",
      );

      final body = json.encode({
        "userId": userId,
        "tasks": [
          {
            "date": formattedDate,
            "description": description,
            "taskType": taskType,
            "task_id": taskId,
            "subTask": subTask,
            "hours": hours,
            "minutes": minutes,
            "status": isCompleted,
            "jobNo": jobNo,
            "inquiryNo": inquiryNo,
            "leadNo": leadNo,
            "latitude": latitude,
            "longitude": longitude,
            "remarks": remarks,
          },
        ],
      });

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: body,
      );

      // print("POST $url");
      // print("Request body: $body");
      // print("Response: ${response.statusCode} ${response.body}");
      print('latitude$latitude');
      print('longitude$longitude');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return data["isError"] == false;
      } else {
        return false;
      }
    } catch (e) {
      print("Exception in addTimesheet: $e");
      return false;
    }
  }

  Future<bool> updateTimesheet({
    required int timeSheetId,
    required DateTime date,
    required String taskType,
    required int taskId,
    required String subTask,
    required int hours,
    required int minutes,
    required bool isCompleted,
    required String description,
    required String remarks,
    String jobNo = '',
    String inquiryNo = '',
    String leadNo = '',
  }) async {
    try {
      final position = await GetCurrentLocation().getCurrentLocation();
      final latitude = position.latitude;
      final longitude = position.longitude;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      int? userId = prefs.getInt('userId');
      String? token = prefs.getString('token');

      if (userId == null || token == null) return false;

      final url = Uri.parse(
        "$baseUrl/employee-management/update-timesheet/$timeSheetId",
      );

      final body = json.encode({
        "userId": userId,
        "date": date.toIso8601String(),
        "description": description,
        "taskType": taskType,
        "task_id": taskId,
        "subTask": subTask,
        "hours": hours,
        "minutes": minutes,
        "status": isCompleted,
        "jobNo": jobNo,
        "inquiryNo": inquiryNo,
        "leadNo": leadNo,
        "latitude": latitude,
        "longitude": longitude,
        "remarks": remarks,
      });

      final response = await http.put(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: body,
      );

      print("PUT $url");
      print("Body: $body");
      print("Response: ${response.statusCode} ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data["isError"] == false;
      } else {
        return false;
      }
    } catch (e) {
      print("Exception in updateTimesheet: $e");
      return false;
    }
  }
}
