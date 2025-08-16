import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:timevalut/profile/pages/UpdateProfile.dart';
import 'package:timevalut/state/auth_cubit.dart';
import 'package:timevalut/state/auth_state.dart';
import 'package:timevalut/theme/CustomColors.dart';
import 'package:timevalut/theme/CustomIcon.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AuthCubit>().fetchUserInfo(); // Call API when screen opens
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Customcolors.white,
        title: Text(
          "My Profile",
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            if (state is AuthLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is AuthUserInfoLoaded) {
              final user = state.user;

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Profile image
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(20),
                      ),
                      child: Image.network(
                        user['profilePic'] ?? '',
                        height: screenHeight * 0.7, // 70% of screen height
                        width: double.infinity, // full width
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: screenHeight * 0.7,
                          color: Colors.grey.shade200,
                          child: const Icon(
                            Icons.person,
                            size: 100,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Username and age
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "${user['userName'] ?? ''}, ${user['age'] ?? ''}",
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => UpdateProfile(
                                        userName: user['userName'] ?? '',
                                        age: user['age'] ?? 18,
                                        bio: user['bio'] ?? '',
                                        profilePic: null, // optional
                                      ),
                                    ),
                                  ).then((_) {
                                    // Refresh profile after returning
                                    context.read<AuthCubit>().fetchUserInfo();
                                  });
                                },
                                icon: SvgPicture.asset(Customicon.editv1),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // About You
                          const Text(
                            "About You",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            user['bio'] ?? 'No bio available',
                            style: TextStyle(
                              fontSize: 16,
                              color: Customcolors.lightBlack,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Location Section
                          const Text(
                            "Location",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildLocationCard(user['location']),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            if (state is AuthError) {
              return Center(child: Text("Error: ${state.error}"));
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildLocationCard(dynamic location) {
    // Debug prints
    print("=== LOCATION DEBUG ===");
    print("Raw location: $location");
    print("Location type: ${location.runtimeType}");

    if (location == null) {
      return _buildNoLocationCard();
    }

    // Parse location data
    Map<String, dynamic>? locationMap;

    try {
      if (location is String) {
        // Location is stored as JSON string in database
        print("Parsing location string: $location");
        final decoded = json.decode(location);
        if (decoded is Map) {
          locationMap = Map<String, dynamic>.from(decoded);
          print("Successfully parsed: $locationMap");
        }
      } else if (location is Map) {
        // Location is already a Map
        locationMap = Map<String, dynamic>.from(location);
        print("Location is already a Map: $locationMap");
      }
    } catch (e) {
      print("Error parsing location: $e");
      return _buildErrorLocationCard(location.toString());
    }

    if (locationMap == null || locationMap.isEmpty) {
      return _buildNoLocationCard();
    }

    // Extract location data
    final city = locationMap['city']?.toString().trim() ?? '';
    final latitude = locationMap['latitude']?.toString() ?? '';
    final longitude = locationMap['longitude']?.toString() ?? '';

    print("Extracted - City: '$city', Lat: '$latitude', Lng: '$longitude'");

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // City display
          if (city.isNotEmpty) ...[
            Row(
              children: [
                Icon(
                  Icons.location_city,
                  color: Colors.blue.shade700,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    city,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            Row(
              children: [
                Icon(
                  Icons.location_off,
                  color: Colors.orange.shade600,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "City not available",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.orange.shade700,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ],

          // Coordinates section
          if (latitude.isNotEmpty && longitude.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.my_location,
                        color: Colors.blue.shade600,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Coordinates",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Latitude",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              latitude,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Longitude",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              longitude,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade800,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // View on Map button
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _buildNoLocationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(Icons.location_off, color: Colors.grey.shade600, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "No location data available",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorLocationCard(String errorData) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red.shade600, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Location data format error",
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "Raw data: $errorData",
            style: TextStyle(
              color: Colors.red.shade600,
              fontSize: 12,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  void _openMap(String latitude, String longitude) {
    // You can implement map opening here
    print("Opening map with coordinates: $latitude, $longitude");

    // Example implementations:
    // 1. Using url_launcher with Google Maps:
    // final url = "https://www.google.com/maps/search/?api=1&query=$latitude,$longitude";
    // launchUrl(Uri.parse(url));

    // 2. Using map_launcher package for native apps:
    // MapLauncher.showMarker(
    //   mapType: MapType.google,
    //   coords: Coords(double.parse(latitude), double.parse(longitude)),
    //   title: "Location",
    // );

    // For now, just show a snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Opening map for: $latitude, $longitude"),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
