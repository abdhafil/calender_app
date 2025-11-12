import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:calender_app/services/storage_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Login user
  Future<String?> loginUser(String email, String password) async {
    try {
      // print('email=$email');
      // print('$password');

      final baseUrl = dotenv.env['API_URL'];
      final loginEndpoint = dotenv.env['LOGIN_ENDPOINT'];

      if (baseUrl == null || loginEndpoint == null) {
        print('missing baseurl');
        return null;
      }

      final apiUrl = "$baseUrl$loginEndpoint";

      // print('api url=$apiUrl');

      final body = jsonEncode({"username": email, "password": password});

      // print('request body:$body');

      final response = await http
          .post(
            Uri.parse(apiUrl),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"username": email, "password": password}),
          )
          .timeout(const Duration(seconds: 10));

      // print('response Stutus:${response.statusCode}');
      // print('response body:${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data["data"]["token"];
        await StorageService().saveToken(token);
        // print('parsed json:$data');

        final userId = data["data"]["userId"];
        // print('userid:$userId');

        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('userId', userId);
        // print('userid saved in shareprefernce');

        if (data['status'] == 200 && data['isError'] == false) {
          // print('login sucess');
          return data['data']['token'];
        } else {
          print('login failed:${data['message']}');
        }
      }
      return null;
    } on SocketException {
      return null;
    } on TimeoutException {
      return null;
    } catch (e) {
      return null;
    }
  }
}
