import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AssignTaskServices {
  final String baseUrl = dotenv.env['API_URL']!;

  Future<bool> assignTask({
    required DateTime fromDate,
    required DateTime toDate,
    required int taskId,
    required String taskType,
    String? jobNumber,
    String? leadNumber,
    String? inquiryNumber,
    required String remarks,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int? userId = prefs.getInt('userId');
      String? token = prefs.getString('token');

      if (userId == null || token == null) return false;

      final url = Uri.parse("$baseUrl/hrm-configurations/assign-task");

      final body = json.encode({
        "assigned_by": userId.toString(),
        "employee_id": userId,
        "from_date": fromDate.toIso8601String().split('T')[0],
        "to_date": toDate.toIso8601String().split('T')[0],
        "task_type": taskType,
        "job_number": jobNumber,
        "lead_number": leadNumber,
        "inquiry_number": inquiryNumber,
        "remarks": remarks,
        "task_id": taskId,
      });

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: body,
      );

      print("POST $url");
      print("Request body: $body");
      print("Response: ${response.statusCode} ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return data["isError"] == false;
      } else {
        return false;
      }
    } catch (e) {
      print("Exception in assigning task: $e");
      return false;
    }
  }
}
