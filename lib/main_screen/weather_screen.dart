import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:weather_app/api/weather_api_key.dart';
// Ensure your controller path is correct
// import 'package:weather_app/controller/weather_controller.dart';
import 'package:weather_app/widgets/glass_widget.dart';

class WeatherScreen extends StatelessWidget {
  final WeatherController controller = Get.put(WeatherController());
  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // We use Get.width and Get.height to make sizes proportional
    final double screenWidth = Get.width;
    final double screenHeight = Get.height;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      // Prevents the background from jumping when the keyboard appears
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // 1. BACKGROUND GRADIENT
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [Colors.black, Colors.grey.shade900] // Dark Theme Colors
                    : [
                        Color(0xFF1D2671),
                        Color(0xFFC33764),
                      ], // Light Theme Colors
              ),
            ),
          ),

          // 2. SCROLLABLE CONTENT
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
              ), // 5% responsive padding
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: Icon(
                          Get.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          Get.changeThemeMode(
                            Get.isDarkMode ? ThemeMode.light : ThemeMode.dark,
                          );

                          // Optional: Only use this if the screen doesn't refresh automatically
                          // Get.forceAppUpdate();
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.02), // 2% responsive gap
                  // SEARCH BAR
                  TextField(
                    controller: searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Enter City...",
                      hintStyle: const TextStyle(color: Colors.white60),
                      prefixIcon: const Icon(Icons.search, color: Colors.white),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.02,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (value) {
                      controller.fetchWeather(value);
                      searchController.clear();
                    },
                  ),

                  SizedBox(height: screenHeight * 0.05),

                  // MAIN CONTENT
                  Obx(() {
                    if (controller.isLoading.value) {
                      return SizedBox(
                        height: screenHeight * 0.5,
                        child: const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                      );
                    }

                    // FIXED: Using .value.isNotEmpty for the error check
                    if (controller.errorMessage.value.isNotEmpty) {
                      return SizedBox(
                        height: screenHeight * 0.5,
                        child: Center(
                          child: Text(
                            controller.errorMessage.value,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: [
                        Text(
                          controller.cityName.value,
                          style: TextStyle(
                            fontSize: screenWidth * 0.08, // 8% of screen width
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        Text(
                          "${controller.temp.value.toInt()}°",
                          style: TextStyle(
                            fontSize: screenWidth * 0.2, // 20% of screen width
                            fontWeight: FontWeight.w200,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          controller.condition.value.toUpperCase(),
                          style: TextStyle(
                            fontSize: screenWidth * 0.045,
                            color: Colors.white70,
                            letterSpacing: 2,
                          ),
                        ),

                        SizedBox(height: screenHeight * 0.06),

                        // STATS GLASS CARD
                        GlassCard(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: screenHeight * 0.02,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildStatColumn(
                                  "Humidity",
                                  "${controller.humidity.value}%",
                                  Icons.water_drop,
                                  screenWidth,
                                ),
                                _buildStatColumn(
                                  "Condition",
                                  controller.condition.value,
                                  Icons.cloud,
                                  screenWidth,
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Added extra space at bottom for scrolling comfort
                        SizedBox(height: screenHeight * 0.1),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(
    String label,
    String value,
    IconData icon,
    double screenWidth,
  ) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: screenWidth * 0.06),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(color: Colors.white60, fontSize: screenWidth * 0.03),
        ),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: screenWidth * 0.04,
          ),
        ),
      ],
    );
  }
}
