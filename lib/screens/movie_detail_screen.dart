import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MovieDetailScreen extends StatefulWidget {
  final String movieId;
  final String title;
  final String? posterUrl;

  const MovieDetailScreen({
    super.key,
    required this.movieId,
    required this.title,
    this.posterUrl,
  });

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  Map<String, dynamic>? _movie;
  List<dynamic> _relatedMovies = [];
  bool _isLoading = true;
  int _castPage = 0;
  static const int _castPerPage = 4;

  // list state
  String? _watchlistId;
  String? _watchedId;
  String? _likedId;
  bool _inWatchlist = false;
  bool _inWatched = false;
  bool _inLiked = false;
  bool _listLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchMovie();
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
        final lists = data['data'] as List<dynamic>;

        for (final list in lists) {
          final systemType = list['systemType'] as String?;
          final listId = list['id'] as String;
          final movies = (list['movies'] as List<dynamic>?) ?? [];
          final containsThis = movies.any((m) {
            final movieId = m['movieId'] as String? ?? m['id'] as String?;
            return movieId == widget.movieId;
          });

          if (systemType == 'watchlist') {
            setState(() {
              _watchlistId = listId;
              _inWatchlist = containsThis;
            });
          } else if (systemType == 'watched') {
            setState(() {
              _watchedId = listId;
              _inWatched = containsThis;
            });
          } else if (systemType == 'liked') {
            setState(() {
              _likedId = listId;
              _inLiked = containsThis;
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Lists fetch error: $e');
    }
  }

  Future<void> _toggleList({
    required String? listId,
    required bool currentState,
    required Function(bool) onUpdate,
  }) async {
    if (listId == null || _listLoading) return;
    setState(() => _listLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) return;

      final headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };
      final baseUrl = 'http://192.168.1.65:3000/api';

      if (currentState) {
        // remove
        await http.delete(
          Uri.parse('$baseUrl/lists/$listId/movies/${widget.movieId}'),
          headers: headers,
        );
        setState(() => onUpdate(false));
      } else {
        // add
        await http.post(
          Uri.parse('$baseUrl/lists/$listId/movies'),
          headers: headers,
          body: jsonEncode({'movieId': widget.movieId}),
        );
        setState(() => onUpdate(true));
      }
    } catch (e) {
      debugPrint('Toggle list error: $e');
    } finally {
      setState(() => _listLoading = false);
    }
  }

  Future<void> _fetchMovie() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) return;

      final headers = {'Authorization': 'Bearer $token'};
      final baseUrl = 'http://192.168.1.65:3000/api';

      final results = await Future.wait([
        http.get(Uri.parse('$baseUrl/movies/${widget.movieId}'), headers: headers),
        http.get(Uri.parse('$baseUrl/movies/${widget.movieId}/related'), headers: headers),
      ]);

      if (results[0].statusCode == 200) {
        final data = jsonDecode(results[0].body);
        setState(() => _movie = data['data']);
      }

      if (results[1].statusCode == 200) {
        final data = jsonDecode(results[1].body);
        setState(() => _relatedMovies = data['data'] as List<dynamic>? ?? []);
      }

      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('Movie detail error: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF49A3C9)))
          : _movie == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.grey, size: 48),
                      const SizedBox(height: 16),
                      const Text('Could not load movie',
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Go Back',
                            style: TextStyle(color: Color(0xFF49A3C9))),
                      ),
                    ],
                  ),
                )
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    final movie = _movie!;
    final backdropUrl = movie['backdropUrl'] as String?;
    final posterUrl = movie['posterUrl'] as String?;
    final title = movie['title'] as String? ?? '';
    final description = movie['description'] as String? ?? 'No description available.';
    final rating = (movie['tmdbRating'] as num?)?.toDouble();
    final voteCount = movie['tmdbVoteCount'] as int?;
    final runtime = movie['runtime'] as int?;
    final status = movie['status'] as String?;
    final releaseDate = movie['releaseDate'] as String?;
    final genres = (movie['genres'] as List<dynamic>?) ?? [];
    final cast = (movie['cast'] as List<dynamic>?) ?? [];
    final year = (releaseDate != null && releaseDate.length >= 4)
        ? releaseDate.substring(0, 4)
        : '';

    final totalPages = (cast.length / _castPerPage).ceil();
    final start = _castPage * _castPerPage;
    final end = (start + _castPerPage).clamp(0, cast.length);
    final visibleCast = cast.sublist(start, end);

    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverAppBar(
          expandedHeight: 260,
          pinned: true,
          backgroundColor: const Color(0xFF0D0D0D),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: backdropUrl != null
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(backdropUrl, fit: BoxFit.cover),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Color(0xFF0D0D0D)],
                          ),
                        ),
                      ),
                    ],
                  )
                : Container(color: const Color(0xFF1B1C20)),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Poster + Info row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: posterUrl != null
                          ? Image.network(posterUrl,
                              width: 100, height: 150, fit: BoxFit.cover)
                          : Container(
                              width: 100,
                              height: 150,
                              color: const Color(0xFF1B1C20)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          if (year.isNotEmpty)
                            Text(year,
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 14)),
                          const SizedBox(height: 8),
                          if (runtime != null)
                            Text('${runtime}m',
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 14)),
                          const SizedBox(height: 8),
                          if (status != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF49A3C9).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(status,
                                  style: const TextStyle(
                                      color: Color(0xFF49A3C9), fontSize: 12)),
                            ),
                          const SizedBox(height: 8),
                          if (rating != null)
                            Row(
                              children: [
                                const Icon(Icons.star,
                                    color: Color(0xFFFFD700), size: 16),
                                const SizedBox(width: 4),
                                Text(rating.toStringAsFixed(1),
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 14)),
                                const SizedBox(width: 4),
                                if (voteCount != null)
                                  Text('($voteCount)',
                                      style: const TextStyle(
                                          color: Colors.grey, fontSize: 12)),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Genres
                if (genres.isNotEmpty) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: genres
                        .map((g) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1B1C20),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(g.toString(),
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 12)),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                ],

                // ── ACTION BUTTONS ──
                Row(
                  children: [
                    // Watched
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _toggleList(
                          listId: _watchedId,
                          currentState: _inWatched,
                          onUpdate: (v) => _inWatched = v,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _inWatched
                                ? const Color(0xFF49A3C9).withOpacity(0.2)
                                : const Color(0xFF1B1C20),
                            borderRadius: BorderRadius.circular(20),
                            border: _inWatched
                                ? Border.all(color: const Color(0xFF49A3C9), width: 1)
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _inWatched
                                    ? Icons.remove_red_eye
                                    : Icons.remove_red_eye_outlined,
                                color: _inWatched
                                    ? const Color(0xFF49A3C9)
                                    : Colors.grey,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Watched',
                                style: TextStyle(
                                  color: _inWatched
                                      ? const Color(0xFF49A3C9)
                                      : Colors.grey,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Watchlist
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _toggleList(
                          listId: _watchlistId,
                          currentState: _inWatchlist,
                          onUpdate: (v) => _inWatchlist = v,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _inWatchlist
                                ? const Color(0xFF49A3C9).withOpacity(0.2)
                                : const Color(0xFF1B1C20),
                            borderRadius: BorderRadius.circular(20),
                            border: _inWatchlist
                                ? Border.all(color: const Color(0xFF49A3C9), width: 1)
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _inWatchlist
                                    ? Icons.bookmark
                                    : Icons.bookmark_outline,
                                color: _inWatchlist
                                    ? const Color(0xFF49A3C9)
                                    : Colors.grey,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _inWatchlist ? 'Watchlisted' : '+ Watchlist',
                                style: TextStyle(
                                  color: _inWatchlist
                                      ? const Color(0xFF49A3C9)
                                      : Colors.grey,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Like
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _toggleList(
                          listId: _likedId,
                          currentState: _inLiked,
                          onUpdate: (v) => _inLiked = v,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _inLiked
                                ? Colors.red.withOpacity(0.15)
                                : const Color(0xFF1B1C20),
                            borderRadius: BorderRadius.circular(20),
                            border: _inLiked
                                ? Border.all(color: Colors.red, width: 1)
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _inLiked
                                    ? Icons.favorite
                                    : Icons.favorite_outline,
                                color: _inLiked ? Colors.red : Colors.grey,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Like',
                                style: TextStyle(
                                  color: _inLiked ? Colors.red : Colors.grey,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Overview
                const Text('Overview',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(description,
                    style: const TextStyle(
                        color: Colors.grey, fontSize: 14, height: 1.6)),
                const SizedBox(height: 24),

                // Cast
                if (cast.isNotEmpty) ...[
                  const Text('Cast',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: visibleCast.map((member) {
                      final person = member['person'];
                      final profileImage = person['profileImage'] as String?;
                      final name = person['name'] as String? ?? '';
                      final character = member['characterName'] as String?;
                      return Expanded(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 34,
                              backgroundColor: const Color(0xFF1B1C20),
                              backgroundImage: profileImage != null
                                  ? NetworkImage(profileImage)
                                  : null,
                              child: profileImage == null
                                  ? const Icon(Icons.person, color: Colors.grey)
                                  : null,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              name,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 11),
                            ),
                            if (character != null)
                              Text(
                                character,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 10),
                              ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: _castPage > 0
                            ? () => setState(() => _castPage--)
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: _castPage > 0
                                ? const Color(0xFF49A3C9).withOpacity(0.2)
                                : const Color(0xFF1B1C20),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.arrow_back_ios,
                                  size: 14,
                                  color: _castPage > 0
                                      ? const Color(0xFF49A3C9)
                                      : Colors.grey),
                              const SizedBox(width: 4),
                              Text('Prev',
                                  style: TextStyle(
                                      color: _castPage > 0
                                          ? const Color(0xFF49A3C9)
                                          : Colors.grey,
                                      fontSize: 13)),
                            ],
                          ),
                        ),
                      ),
                      Text('${_castPage + 1} / $totalPages',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 13)),
                      GestureDetector(
                        onTap: _castPage < totalPages - 1
                            ? () => setState(() => _castPage++)
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: _castPage < totalPages - 1
                                ? const Color(0xFF49A3C9).withOpacity(0.2)
                                : const Color(0xFF1B1C20),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Text('Next',
                                  style: TextStyle(
                                      color: _castPage < totalPages - 1
                                          ? const Color(0xFF49A3C9)
                                          : Colors.grey,
                                      fontSize: 13)),
                              const SizedBox(width: 4),
                              Icon(Icons.arrow_forward_ios,
                                  size: 14,
                                  color: _castPage < totalPages - 1
                                      ? const Color(0xFF49A3C9)
                                      : Colors.grey),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],

                // Related Movies header
                if (_relatedMovies.isNotEmpty) ...[
                  const Text('Related Movies',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),

        // Related Movies grid
        if (_relatedMovies.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final related = _relatedMovies[index];
                  final relatedPoster = related['posterUrl'] as String?;
                  final relatedTitle = related['title'] as String? ?? '';
                  final relatedId = related['id']?.toString() ?? '';
                  final relatedRating =
                      (related['tmdbRating'] as num?)?.toDouble();

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MovieDetailScreen(
                            movieId: relatedId,
                            title: relatedTitle,
                            posterUrl: relatedPoster,
                          ),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: relatedPoster != null
                                ? Image.network(
                                    relatedPoster,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: const Color(0xFF1B1C20),
                                      child: const Icon(Icons.movie,
                                          color: Colors.grey),
                                    ),
                                  )
                                : Container(
                                    color: const Color(0xFF1B1C20),
                                    child: const Icon(Icons.movie,
                                        color: Colors.grey),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          relatedTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12),
                        ),
                        if (relatedRating != null)
                          Row(
                            children: [
                              const Icon(Icons.star,
                                  color: Color(0xFFFFD700), size: 12),
                              const SizedBox(width: 2),
                              Text(
                                relatedRating.toStringAsFixed(1),
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 11),
                              ),
                            ],
                          ),
                      ],
                    ),
                  );
                },
                childCount: _relatedMovies.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.55,
              ),
            ),
          ),
      ],
    );
  }
}