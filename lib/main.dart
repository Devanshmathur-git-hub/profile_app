import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const ProfileScreen(),
    );
  }
}

/// Simple config so you can easily point the app
/// to a different backend if needed.
const String _baseUrl = 'http://localhost:3000';

class Profile {
  final String name;
  final String title;
  final int projects;
  final int followers;
  final double rating;
  final List<MenuItem> menuItems;

  const Profile({
    required this.name,
    required this.title,
    required this.projects,
    required this.followers,
    required this.rating,
    required this.menuItems,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      name: json['name'] as String,
      title: json['title'] as String,
      projects: json['projects'] as int,
      followers: json['followers'] as int,
      rating: (json['rating'] as num).toDouble(),
      menuItems: (json['menu'] as List<dynamic>)
          .map((item) => MenuItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MenuItem {
  final String icon;
  final String title;

  const MenuItem({required this.icon, required this.title});

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      icon: json['icon'] as String,
      title: json['title'] as String,
    );
  }
}

Future<Profile> fetchProfile() async {
  final uri = Uri.parse('$_baseUrl/api/profile');
  final response = await http.get(uri);

  if (response.statusCode == 200) {
    final data = json.decode(response.body) as Map<String, dynamic>;
    return Profile.fromJson(data);
  } else {
    throw Exception('Failed to load profile (${response.statusCode})');
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Profile> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = fetchProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("User Dashboard"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: FutureBuilder<Profile>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 48),
                    const SizedBox(height: 12),
                    const Text(
                      'Failed to load profile',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _profileFuture = fetchProfile();
                        });
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    )
                  ],
                ),
              ),
            );
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No profile data'));
          }

          final profile = snapshot.data!;

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                // Profile Header
                const CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.person, size: 80, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  profile.name,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text(
                  profile.title,
                  style: const TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 30),

                // Stats Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatCard("Projects", profile.projects.toString()),
                    _buildStatCard("Followers", profile.followers.toString()),
                    _buildStatCard("Rating", profile.rating.toStringAsFixed(1)),
                  ],
                ),

                const SizedBox(height: 30),

                // Action Buttons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      for (final item in profile.menuItems)
                        _buildMenuTile(_iconFromName(item.icon), item.title),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          // For now just show a snackbar to prove it's functional.
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Edit Profile tapped')),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text("Edit Profile"),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Custom Widget Builder for Stats
  Widget _buildStatCard(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }

  // Custom Widget Builder for List Items
  Widget _buildMenuTile(IconData icon, String title) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          // Basic interaction so the tile is functional.
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title tapped')),
          );
        },
      ),
    );
  }

  IconData _iconFromName(String name) {
    switch (name) {
      case 'settings':
        return Icons.settings;
      case 'notifications':
        return Icons.notifications;
      case 'help':
        return Icons.help_outline;
      case 'privacy':
        return Icons.privacy_tip_outlined;
      default:
        return Icons.chevron_right;
    }
  }
}







