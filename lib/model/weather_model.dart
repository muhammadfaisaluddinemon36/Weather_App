class WeatherModel {
  final String cityName;
  final double temperature;
  final double feelsLike;
  final String condition;
  final double windSpeed;
  final double humidity;
  final String iconUrl;

  WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.condition,
    required this.windSpeed,
    required this.humidity,
    required this.iconUrl,
  });

  factory WeatherModel.fromJson(Map<String, dynamic>? data) {
    if (data == null) {
      throw Exception("Weather API returned null response");
    }

    final location = data["location"] ?? {};
    final current = data["current"] ?? {};
    final conditionData = current["condition"] ?? {};

    return WeatherModel(
      cityName: location["name"]?.toString() ?? "Unknown",

      temperature: (current["temp_c"] as num?)?.toDouble() ?? 0.0,

      feelsLike: (current["feelslike_c"] as num?)?.toDouble() ?? 0.0,

      condition: conditionData["text"]?.toString() ?? "Unknown",

      windSpeed: (current["wind_kph"] as num?)?.toDouble() ?? 0.0,

      humidity: (current["humidity"] as num?)?.toDouble() ?? 0.0,

      iconUrl: conditionData["icon"] == null
          ? "https://cdn-icons-png.flaticon.com/512/1163/1163661.png"
          : "https:${conditionData["icon"]}",
    );
  }
}

class LocationData {
  final double latitude;
  final double longitude;

  LocationData({required this.latitude, required this.longitude});
}
