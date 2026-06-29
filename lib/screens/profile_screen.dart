import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fluttersdk_wind/fluttersdk_wind.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String username = '';
  String email = '';
  String? avatarUrl;
  int filmsCount = 0;
  int thisYearCount = 0;
  int followingCount = 0;
  int followersCount = 0;
  bool _isLoading = true;

  File? _profileImage;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) return;

      final response = await http.get(
        Uri.parse('http://192.168.1.65:3000/api/auth/profile/me'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = data['user'];
        setState(() {
          username = user['username'] ?? '';
          email = user['email'] ?? '';
          avatarUrl = user['avatar_url'];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint('Profile fetch error: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (picked != null) {
        setState(() {
          _profileImage = File(picked.path);
        });
        // TODO: upload to API
        // await ApiService.uploadProfilePhoto(_profileImage!);
      }
    } catch (e) {
      debugPrint('Image pick error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open gallery. Check permissions.')),
        );
      }
    }
  }

  void _goToEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(username: username),
      ),
    );
    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        username = result['username'] ?? username;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF49A3C9)),
      );
    }

    return SingleChildScrollView(
      child: WDiv(
        className: 'flex flex-col px-6 py-6',
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: const Color(0xFF49A3C9),
                      backgroundImage: _profileImage != null
                          ? FileImage(_profileImage!) as ImageProvider
                          : (avatarUrl != null
                              ? NetworkImage(avatarUrl!)
                              : null),
                      child: (_profileImage == null && avatarUrl == null)
                          ? Text(
                              username.isNotEmpty
                                  ? username[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold),
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Color(0xFF49A3C9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt,
                            color: Colors.white, size: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: WDiv(
                  className: 'flex flex-col',
                  children: [
                    WText(username,
                        className: 'text-white text-2xl font-bold'),
                    WDiv(className: 'h-3'),
                    GestureDetector(
                      onTap: _goToEditProfile,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('EDIT PROFILE',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          WDiv(className: 'h-8'),

          Row(
            children: [
              _statColumn('FILMS', filmsCount),
              _statColumn('2026', thisYearCount),
              _statColumn('FOLLOWING', followingCount),
              _statColumn('FOLLOWERS', followersCount),
            ],
          ),
          WDiv(className: 'h-10'),

          Row(
            children: const [
              Icon(Icons.favorite_border, color: Colors.grey, size: 16),
              SizedBox(width: 6),
              Text('FAVORITE FILMS',
                  style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1)),
            ],
          ),
          WDiv(className: 'h-3'),
          _favoriteFilmsRow(),
          WDiv(className: 'h-10'),

          WText('RECENT REVIEWS',
              className: 'text-gray-400 text-xs font-bold tracking-widest'),
          WDiv(className: 'h-3'),
          WText('No reviews yet.', className: 'text-gray-500'),
          WDiv(className: 'h-10'),
        ],
      ),
    );
  }

  Widget _statColumn(String label, int count) {
    return Expanded(
      child: WDiv(
        className: 'flex flex-col items-center',
        children: [
          Text('$count',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _favoriteFilmsRow() {
    return SizedBox(
      height: 165,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 2,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              width: 110,
              height: 165,
              decoration: BoxDecoration(
                color: const Color(0xFF1B1C20),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        },
      ),
    );
  }
}
