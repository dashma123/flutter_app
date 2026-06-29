import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttersdk_wind/fluttersdk_wind.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart'; // <-- NEW: gives access to routeObserver

class ListsScreen extends StatefulWidget {
  const ListsScreen({super.key});

  @override
  State<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends State<ListsScreen> with RouteAware { // <-- NEW: "with RouteAware"
  List<dynamic> _lists = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchLists();
  }

  // ── NEW: subscribe to route changes ──
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context) as PageRoute);
  }

  // ── NEW: unsubscribe when this screen is destroyed ──
  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  // ── NEW: called automatically when you come BACK to this screen ──
  @override
  void didPopNext() {
    _fetchLists();
  }

  Future<void> _fetchLists() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) return;

      final response = await http.get(
        Uri.parse('http://192.168.1.65:3000/api/lists'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _lists = data['data'];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint('Lists fetch error: $e');
      setState(() => _isLoading = false);
    }
  }

  IconData _getListIcon(String? systemType) {
    switch (systemType) {
      case 'watchlist':
        return Icons.bookmark_outline;
      case 'liked':
        return Icons.favorite_outline;
      case 'watched':
        return Icons.check_circle_outline;
      default:
        return Icons.list_alt_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF49A3C9)),
      );
    }

    return RefreshIndicator( // <-- NEW: wraps the scroll view for pull-to-refresh
      color: const Color(0xFF49A3C9),
      onRefresh: _fetchLists,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(), // <-- NEW: needed for RefreshIndicator to work
        child: WDiv(
          className: 'flex flex-col px-6 py-6',
          children: [
            WText('MY LISTS', className: 'text-white text-2xl font-bold'),
            WDiv(className: 'h-2'),
            WText('Your curated collections', className: 'text-gray-400'),
            WDiv(className: 'h-2'),
            WText(
              'Create watchlists, loved films, and organization for everything you\'re exploring.',
              className: 'text-gray-500',
            ),
            WDiv(className: 'h-8'),

            if (_lists.isEmpty)
              Center(
                child: WDiv(
                  className: 'flex flex-col items-center',
                  children: [
                    const Icon(Icons.movie_filter_outlined,
                        color: Colors.grey, size: 48),
                    WDiv(className: 'h-4'),
                    WText(
                      'No lists found yet. Create one from your first favorite movie.',
                      className: 'text-gray-500 text-center',
                    ),
                  ],
                ),
              )
            else
              ...(_lists.map((list) {
                final movieCount = list['_count']['movies'] as int;
                final systemType = list['systemType'] as String?;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B1C20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF49A3C9).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          _getListIcon(systemType),
                          color: const Color(0xFF49A3C9),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              list['name'],
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$movieCount ${movieCount == 1 ? 'movie' : 'movies'}',
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right,
                          color: Colors.grey, size: 20),
                    ],
                  ),
                );
              }).toList()),
          ],
        ),
      ),
    );
  }
}