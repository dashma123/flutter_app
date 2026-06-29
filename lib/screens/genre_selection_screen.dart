import 'package:flutter/material.dart';
import 'package:fluttersdk_wind/fluttersdk_wind.dart';

class GenreSelectionScreen extends StatefulWidget {
  const GenreSelectionScreen({super.key});

  @override
  State<GenreSelectionScreen> createState() => _GenreSelectionScreenState();
}

class _GenreSelectionScreenState extends State<GenreSelectionScreen> {
  final Set<String> _selectedGenres = {};

  final List<List<String>> _genreRows = const [
    ['Romance', 'Slice of Life'],
    ['Action', 'Horror', 'Sci-Fi'],
    ['Comedy', 'Thriller'],
    ['Adventure', 'Documentary'],
    ['Musical', 'Crime', 'Fantasy'],
  ];

  void _toggleGenre(String genre) {
    setState(() {
      if (_selectedGenres.contains(genre)) {
        _selectedGenres.remove(genre);
      } else {
        _selectedGenres.add(genre);
      }
    });
  }

  void _handleSkip() {
    debugPrint('Genre selection skipped');
    Navigator.pushReplacementNamed(context, '/home');
  }

  void _handleContinue() {
    debugPrint('Selected genres: $_selectedGenres');
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: WDiv(
            className: 'flex flex-col px-8 py-10',
            children: [
              WText(
                "Welcome, let's personalize your recommendations!",
                className: 'text-white text-3xl font-bold',
              ),
              WDiv(className: 'h-4'),
              WText(
                'Select your preferred genre for better recommendations or you can skip it',
                className: 'text-gray-400',
              ),
              WDiv(className: 'h-10'),

              for (int i = 0; i < _genreRows.length; i++) ...[
                _buildGenreRow(_genreRows[i]),
                if (i != _genreRows.length - 1) WDiv(className: 'h-4'),
              ],

              WDiv(className: 'h-16'),

              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _handleSkip,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B6B6B),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                        ),
                        child: const Text(
                          'Skip',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _handleContinue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFD60A),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                        ),
                        child: const Text(
                          'Continue',
                          style: TextStyle(
                              color: Colors.black,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              WDiv(className: 'h-8'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenreRow(List<String> genres) {
    return Row(
      children: [
        for (int i = 0; i < genres.length; i++) ...[
          _genreChip(genres[i]),
          if (i != genres.length - 1) const SizedBox(width: 12),
        ],
      ],
    );
  }

  Widget _genreChip(String genre) {
    final isSelected = _selectedGenres.contains(genre);
    return GestureDetector(
      onTap: () => _toggleGenre(genre),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF49A3C9) : Colors.white,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          genre,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}