import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';
import '../widgets/movie_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MovieService _service = MovieService();
  final TextEditingController _searchCtrl = TextEditingController();

  List<Movie> _movies = [];
  bool _isLoading = true;
  bool _isSearching = false;
  String _errorMsg = '';

  @override
  void initState() {
    super.initState();
    _loadPopular();
  }

  Future<void> _loadPopular() async {
    setState(() {
      _isLoading = true;
      _errorMsg = '';
    });
    try {
      final movies = await _service.getPopularMovies();
      setState(() {
        _movies = movies;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMsg = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      _loadPopular();
      return;
    }
    setState(() {
      _isLoading = true;
      _isSearching = true;
      _errorMsg = '';
    });
    try {
      final movies = await _service.searchMovies(query);
      setState(() {
        _movies = movies;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMsg = e.toString();
        _isLoading = false;
      });
    }
  }

  void _goToDetail(Movie movie) {
    context.push('/movie/${movie.id}', extra: movie);
    // Spring의 redirect("/movie/" + id) 와 동일한 느낌
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 헤더
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '🎬 MovieSearch',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      if (_isSearching)
                        TextButton(
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _isSearching = false);
                            _loadPopular();
                          },
                          child: const Text(
                            '초기화',
                            style: TextStyle(color: Colors.amber),
                          ),
                        ),
                      // ✅ 찜 목록 버튼
                      IconButton(
                        icon: const Icon(
                          Icons.favorite,
                          color: Colors.redAccent,
                        ),
                        onPressed: () => context.push('/favorites'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 검색바
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: '영화 제목을 검색하세요...',
                  hintStyle: const TextStyle(color: Colors.white38),
                  prefixIcon: const Icon(Icons.search, color: Colors.white38),
                  filled: true,
                  fillColor: const Color(0xFF16213E),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: _search,
                textInputAction: TextInputAction.search,
              ),
            ),

            // 섹션 타이틀
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                _isSearching ? '검색 결과' : '지금 인기 있는 영화',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),

            // 영화 그리드
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.amber),
                    )
                  : _errorMsg.isNotEmpty
                  ? Center(
                      child: Text(
                        _errorMsg,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    )
                  : _movies.isEmpty
                  ? const Center(
                      child: Text(
                        '검색 결과가 없습니다.',
                        style: TextStyle(color: Colors.white54),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.65,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                      itemCount: _movies.length,
                      itemBuilder: (_, i) => MovieCard(
                        movie: _movies[i],
                        onTap: () => _goToDetail(_movies[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
