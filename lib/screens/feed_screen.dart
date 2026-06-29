import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttersdk_wind/fluttersdk_wind.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> with RouteAware {
  List<dynamic> _feed = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchFeed();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context) as PageRoute);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _fetchFeed();
  }

  Future<void> _fetchFeed() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Not logged in';
        });
        return;
      }

      final response = await http.get(
        Uri.parse('http://192.168.1.65:3000/api/feed'),
        headers: {'Authorization': 'Bearer $token'},
      );

      debugPrint('FEED STATUS: ${response.statusCode}');
      debugPrint('FEED BODY: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _feed = data['data'] ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Server returned ${response.statusCode}';
        });
      }
    } catch (e) {
      debugPrint('Feed fetch error: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not connect: $e';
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

    return RefreshIndicator(
      color: const Color(0xFF49A3C9),
      onRefresh: _fetchFeed,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: WDiv(
          className: 'flex flex-col px-6 py-6',
          children: [
            WText('YOUR FEED', className: 'text-white text-2xl font-bold'),
            WDiv(className: 'h-8'),

            if (_errorMessage != null)
              Center(
                child: WDiv(
                  className: 'flex flex-col items-center',
                  children: [
                    const Icon(Icons.error_outline, color: Colors.grey, size: 48),
                    WDiv(className: 'h-4'),
                    WText(
                      _errorMessage!,
                      className: 'text-gray-500 text-center',
                    ),
                  ],
                ),
              )
            else if (_feed.isEmpty)
              Center(
                child: WDiv(
                  className: 'flex flex-col items-center',
                  children: [
                    const Icon(Icons.dynamic_feed, color: Colors.grey, size: 48),
                    WDiv(className: 'h-4'),
                    WText(
                      'No activity yet. Follow users or watch movies to see activity here.',
                      className: 'text-gray-500 text-center',
                    ),
                  ],
                ),
              )
            else
              ...(_feed.map((item) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B1C20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.toString(), // placeholder until we see real shape
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                );
              }).toList()),
          ],
        ),
      ),
    );
  }
}