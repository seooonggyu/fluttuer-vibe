import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class MovieService {
  // ⚠️ 여기에 발급받은 API 키 입력 (Bearer 토큰 방식)
  static const String _token =
      'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI3NWQxZjNlZGZkZmQwZThkOGZkZGU0NmQ0MzUxMTg0OSIsIm5iZiI6MTc3NDE3MDE1My4zMjE5OTk4LCJzdWIiOiI2OWJmYjAyOWFmNDIzMTI4NGI0ZmVlOTQiLCJzY29wZXMiOlsiYXBpX3JlYWQiXSwidmVyc2lvbiI6MX0.HxadShkmw63YWZy4qMiR4aS9s5HjhOxLHPRwzanigYw';
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  Map<String, String> get _headers => {
    'Authorization': 'Bearer $_token',
    'accept': 'application/json',
  };

  Future<List<Movie>> getPopularMovies() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/movie/popular?language=ko-KR&page=1'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['results'] as List).map((e) => Movie.fromJson(e)).toList();
    }
    throw Exception('인기 영화 로드 실패');
  }

  Future<List<Movie>> searchMovies(String query) async {
    final encoded = Uri.encodeComponent(query);
    final response = await http.get(
      Uri.parse('$_baseUrl/search/movie?query=$encoded&language=ko-KR&page=1'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['results'] as List).map((e) => Movie.fromJson(e)).toList();
    }
    throw Exception('검색 실패');
  }

  // 기존 코드 아래에 추가
  Future<Movie> getMovieById(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/movie/$id?language=ko-KR'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      return Movie.fromJson(json.decode(response.body));
    }
    throw Exception('영화 정보 로드 실패');
  }
}
