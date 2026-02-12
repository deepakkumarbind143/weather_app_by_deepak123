import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class WeatherController extends GetxController {
  var isLoading = false.obs;
  var cityName = "Search a City".obs;
  var temp = 0.0.obs;
  var humidity = 0.obs;
  var condition = "---".obs;
  var errorMessage = "".obs;

  final String apiKey = "9ba3f14011d81f0727713a46cfa38c3b";

  Future<void> fetchWeather(String city) async {
    if (city.isEmpty) return;

    try {
      isLoading(true);
      errorMessage("");
      final response = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric',
        ),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        cityName.value = data['name'];
        temp.value = data['main']['temp'].toDouble();
        humidity.value = data['main']['humidity'];
        condition.value = data['weather'][0]['main'];
      } else {
        errorMessage.value = "City not found. Try again!";
      }
    } catch (e) {
      errorMessage.value = "Network Error. Check connection.";
    } finally {
      isLoading(false);
    }
  }
}
