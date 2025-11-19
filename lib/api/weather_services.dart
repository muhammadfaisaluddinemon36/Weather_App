import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String apiKey = "72e7e4f689134be0b3640336252309";
  final String baseUrl = "http://api.weatherapi.com/v1";

  Future<Map<String, dynamic>> fetchWeatherByCity(String cityName) async {
    final url = Uri.parse('$baseUrl/current.json?key=$apiKey&q=$cityName&aqi=no');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw ('Failed to fetch weather data');
    }
  }
}
