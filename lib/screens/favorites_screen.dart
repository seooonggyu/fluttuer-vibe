import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../providers/favorite_provider.dart';
import '../services/movie_service.dart';
import '../widgets/movie_card.dart';
import 'detail_screen.dart';
import 'package:go_router/go_router.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final MovieService _movieService = MovieService();
  List<Movie> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);

    // Provider에서 찜한 ID 목록 가져오기 (구독 없이 한 번만 읽기)
    final ids = context.read<FavoriteProvider>().favoriteIds;

    final movies = <Movie>[];
    for (final id in ids) {
      try {
        final result = await _movieService.getMovieById(id);
        movies.add(result);
      } catch (_) {}
    }

    setState(() {
      _favorites = movies;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('❤️ 찜한 영화', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : _favorites.isEmpty
          ? const Center(
              child: Text(
                '찜한 영화가 없습니다.',
                style: TextStyle(color: Colors.white54),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _favorites.length,
              itemBuilder: (_, i) => MovieCard(
                movie: _favorites[i],
                onTap: () => context.push(
                  '/movie/${_favorites[i].id}',
                  extra: _favorites[i],
                ),
              ),
            ),
    );
  }
}
