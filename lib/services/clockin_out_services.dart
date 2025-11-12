import 'package:flutter_dotenv/flutter_dotenv.dart';

class ClockinOutServices {
  final String baseUrl = dotenv.env['API_URL']!;
  
}
