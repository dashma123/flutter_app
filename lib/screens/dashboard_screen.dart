import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttersdk_wind/fluttersdk_wind.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'lists_screen.dart';
import 'feed_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'movie_detail_screen.dart';
import 'movies_list_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: const [
            _HomeTab(),
            ListsScreen(),
            FeedScreen(),
            ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF15161A),
        currentIndex: _currentIndex,
        onTap: _onNavTap,
        selectedItemColor: const Color(0xFF49A3C9),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Lists'),
          BottomNavigationBarItem(icon: Icon(Icons.dynamic_feed), label: 'Feed'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  const _HomeTab();

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  List<dynamic> _popularMovies = [];
  List<dynamic> _topRatedMovies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMovies();
  }

  Future<void> _fetchMovies() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) return;

      final headers = {'Authorization': 'Bearer $token'};

      final responses = await Future.wait([
        http.get(Uri.parse('http://192.168.1.65:3000/api/movies/popular'), headers: headers),
        http.get(Uri.parse('http://192.168.1.65:3000/api/movies/top-rated'), headers: headers),
      ]);

      if (responses[0].statusCode == 200) {
        final data = jsonDecode(responses[0].body);
        setState(() => _popularMovies = data['data']);
      }
      if (responses[1].statusCode == 200) {
        final data = jsonDecode(responses[1].body);
        setState(() => _topRatedMovies = data['data']);
      }

      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('Movies fetch error: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: WDiv(
        className: 'flex flex-col px-6 py-6',
        children: [
          _buildHeader(),
          WDiv(className: 'h-6'),
          _buildSearchBar(),
          WDiv(className: 'h-8'),
          _sectionHeader('POPULAR FILMS'),
          WDiv(className: 'h-3'),
          _isLoading ? _shimmerRow() : _posterRow(_popularMovies),
          WDiv(className: 'h-8'),
          _sectionHeader('TOP RATED'),
          WDiv(className: 'h-3'),
          _isLoading ? _shimmerRow() : _posterRow(_topRatedMovies),
          WDiv(className: 'h-8'),
          _proBanner(),
          WDiv(className: 'h-6'),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        WText('FILMMOSAIC',
            className: 'text-white text-lg font-bold tracking-widest'),
        GestureDetector(
          onTap: _logout,
          child: const Icon(Icons.logout, color: Colors.white, size: 22),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1C20),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.grey, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              style: const TextStyle(color: Colors.white, fontSize: 15),
              decoration: const InputDecoration(
                hintText: 'Search movies...',
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
              onSubmitted: (value) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const SearchScreen()),
  );
},
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        WText(title,
            className: 'text-gray-400 text-sm font-bold tracking-widest'),
        GestureDetector(
          onTap: () => Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => MoviesListScreen(
      title: title,
      endpoint: title == 'POPULAR FILMS'
          ? 'movies/popular'
          : 'movies/top-rated',
    ),
  ),
),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2B30),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('MORE',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _posterRow(List<dynamic> movies) {
    if (movies.isEmpty) {
      return const SizedBox(
        height: 165,
        child: Center(
          child: Text('No movies found', style: TextStyle(color: Colors.grey)),
        ),
      );
    }
    return SizedBox(
      height: 165,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          final posterUrl = movie['posterUrl'] as String?;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MovieDetailScreen(
                    movieId: movie['id'],
                    title: movie['title'] ?? '',
                    posterUrl: posterUrl,
                  ),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: posterUrl != null
                    ? Image.network(
                        posterUrl,
                        width: 110,
                        height: 165,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 110,
                          height: 165,
                          color: const Color(0xFF1B1C20),
                          child: const Icon(Icons.broken_image, color: Colors.grey),
                        ),
                      )
                    : Container(
                        width: 110,
                        height: 165,
                        color: const Color(0xFF1B1C20),
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _shimmerRow() {
    return SizedBox(
      height: 165,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 6,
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

  Widget _proBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF15161A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: WDiv(
        className: 'flex flex-col',
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD60A),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text('PRO',
                style: TextStyle(
                    color: Colors.black,
                    fontSize: 11,
                    fontWeight: FontWeight.bold)),
          ),
          WDiv(className: 'h-4'),
          WText('Unlock the next chapter of your film journey',
              className: 'text-white text-xl font-bold'),
        ],
      ),
    );
  }
}
// patch applied
