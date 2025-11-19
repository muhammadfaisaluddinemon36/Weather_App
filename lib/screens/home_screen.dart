import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:weather_app/screens/history.dart';
import 'package:weather_app/api/weather_services.dart';
import 'package:weather_app/model/weather_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _weatherService = WeatherService();
  WeatherModel? _weatherModel;
  bool isLoading = true;
  String? errorMessage;


  Future<Position> _getCurrentLocation() async {
    bool servicesEnabled = await Geolocator.isLocationServiceEnabled();

    if (!servicesEnabled) {
      await Geolocator.openLocationSettings();
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Location permission denied.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions permanently denied.');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadWeatherData();
  }

  // --------------------------
  // LOAD WEATHER DATA
  // --------------------------
  Future<void> _loadWeatherData() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      // Location
      Position position = await _getCurrentLocation();
      double latitude = position.latitude;
      double longitude = position.longitude;

      // Reverse geocoding
      List<Placemark> placemarks =
          await placemarkFromCoordinates(latitude, longitude);

      String cityName = placemarks.isNotEmpty
          ? (placemarks.first.locality?.isNotEmpty == true
              ? placemarks.first.locality!
              : placemarks.first.subAdministrativeArea ?? "London")
          : "London";

      // Weather API call
      final weatherData = await _weatherService.fetchWeatherByCity(cityName);

      if (weatherData == null) {
        throw Exception("Weather API returned null data.");
      }

      _weatherModel = WeatherModel.fromJson(weatherData);

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load weather: $e';
      });
    }
  }

  // --------------------------
  // UI
  // --------------------------
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF010917),
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    if (errorMessage != null) {
      return Scaffold(
        backgroundColor: const Color(0xFF010917),
        body: Center(
          child: Text(
            '⚠️ $errorMessage',
            style: const TextStyle(fontSize: 18, color: Colors.red),
          ),
        ),
      );
    }

    final model = _weatherModel!; // SAFE: only reached if non-null

    return Scaffold(
      backgroundColor: const Color(0xFF010917),
      appBar: AppBar(
        backgroundColor: const Color(0xFF010917),
        toolbarHeight: 100,
        title: const Text('Weather', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadWeatherData,
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),

            // CITY NAME
            Text(
              model.cityName,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 5),
            const Text(
              'Today',
              style: TextStyle(fontSize: 16, color: Color(0xFFB2BEB5)),
            ),

            const SizedBox(height: 20),

            // WEATHER ICON
            Image.network(
              model.iconUrl,
              height: 120,
              width: 120,
              errorBuilder: (c, e, s) => const Icon(Icons.cloud, size: 80, color: Colors.white),
            ),

            // TEMPERATURE
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFFFFFFFF), Color(0xFFB2BEB5)],
              ).createShader(bounds),
              child: Text(
                '${model.temperature.toStringAsFixed(1)}°',
                style: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),

            // CONDITION
            Text(
              model.condition,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 30),

            // WEATHER DETAIL ROW
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                infoTile('Feels Like', '${model.feelsLike.toStringAsFixed(1)}°'),
                const SizedBox(width: 20),
                infoTile('Wind', '${model.windSpeed.toStringAsFixed(1)} km/h'),
                const SizedBox(width: 20),
                infoTile('Humidity', '${model.humidity.toStringAsFixed(1)}%'),
              ],
            ),

            const SizedBox(height: 30),

            // TODAY HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Today",
                    style: TextStyle(fontSize: 26, color: Colors.white),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HistoryScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      "View Full Report",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFADD8E6),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // DUMMY HOURLY FORECAST (YOU CAN REPLACE LATER)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(
                  5,
                  (index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      children: const [
                        Image(
                          image: AssetImage('assets/images/ic_cloudy_moon.png'),
                          height: 50,
                        ),
                        Text(
                          '2:00 AM',
                          style: TextStyle(
                            color: Color(0xFFB2BEB5),
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '36°',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --------------------------
  // INFO TILES
  // --------------------------
  Widget infoTile(String title, String value) {
    return Column(
      children: [
        Text(title,
            style: const TextStyle(color: Color(0xFFB2BEB5), fontSize: 16)),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
              color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
