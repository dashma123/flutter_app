import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'movie_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<dynamic> _results = [];
  bool _isLoading = false;
  bool _hasSearched = false;
  Timer? _debounce;

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _hasSearched = false;
      });
      return;
    }

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) return;

      final response = await http.get(
        Uri.parse('http://192.168.1.65:3000/api/movies/search?q=${Uri.encodeComponent(query)}'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _results = data['data']['movies'];
          _isLoading = false;
          _hasSearched = true;
        });
      } else {
        setState(() {
          _isLoading = false;
          _hasSearched = true;
        });
      }
    } catch (e) {
      debugPrint('Search error: $e');
      setState(() {
        _isLoading = false;
        _hasSearched = true;
      });
    }
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () => _search(value));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search movies...',
            hintStyle: TextStyle(color: Colors.grey),
            border: InputBorder.none,
          ),
          onChanged: _onChanged,
          onSubmitted: _search,
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF49A3C9)))
          : !_hasSearched
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search, color: Colors.grey, size: 48),
                      SizedBox(height: 16),
                      Text('Search for movies', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : _results.isEmpty
                  ? const Center(
                      child: Text('No results found', style: TextStyle(color: Colors.grey)),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final movie = _results[index];
                        final posterUrl = movie['posterUrl'] as String?;
                        final title = movie['title'] as String? ?? '';
                        final year = (movie['releaseDate'] as String?)?.substring(0, 4) ?? '';
                        final rating = movie['tmdbRating'] as double?;

                        return GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MovieDetailScreen(
                                movieId: movie['id'],
                                title: title,
                                posterUrl: posterUrl,
                              ),
                            ),
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B1C20),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: posterUrl != null
                                      ? Image.network(posterUrl, width: 60, height: 90, fit: BoxFit.cover)
                                      : Container(width: 60, height: 90, color: const Color(0xFF2A2B30)),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(title,
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 6),
                                      if (year.isNotEmpty)
                                        Text(year, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                      const SizedBox(height: 6),
                                      if (rating != null)
                                        Row(
                                          children: [
                                            const Icon(Icons.star, color: Color(0xFFFFD700), size: 14),
                                            const SizedBox(width: 4),
                                            Text(rating.toStringAsFixed(1),
                                                style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right, color: Colors.grey),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
