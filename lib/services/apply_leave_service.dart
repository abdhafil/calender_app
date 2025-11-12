import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApplyLeaveService {
  final String baseUrl = dotenv.env['API_URL']!;

  Future<List<Map<String, dynamic>>> fetchLeaveTypes() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      int? userId = prefs.getInt('userId');

      if (token == null || userId == null) return [];

      final url = Uri.parse("$baseUrl/leaves/leaveTypes/$userId");
      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonBody = json.decode(response.body);
        final List<dynamic> data = jsonBody["data"] ?? [];

        return data
            .map<Map<String, dynamic>>(
              (e) => {"id": e["leave_type_id"], "leave_type": e["leave_type"]},
            )
            .toList();
      } else {
        print("Error fetching leave types: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Error fetching leave types: $e");
      return [];
    }
  }

  Future<bool> applyLeave({
    required DateTime startDate,
    required DateTime endDate,
    required bool isStartDateHalfDay,
    required bool isEndDateHalfDay,
    required double appliedDays,
    required String reason,
    required int leaveTypeId,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int? userId = prefs.getInt('userId');
      String? token = prefs.getString('token');

      if (userId == null || token == null) return false;

      final url = Uri.parse("$baseUrl/leaves/apply-leave-request");

      final body = json.encode({
        "startDate": startDate.toIso8601String().split('T')[0],
        "isEndDateHalfDay": isEndDateHalfDay,
        "isStartDateHalfDay": isStartDateHalfDay,
        "endDate": endDate.toIso8601String().split('T')[0],
        "appliedDays": appliedDays,
        "reason": reason,
        "leaveTypeId": leaveTypeId,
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
      print("Exception in applying leave: $e");
      return false;
    }
  }
}
