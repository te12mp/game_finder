import 'dart:convert';
import 'package:http/http.dart';
import '../config/api_key.dart';
import '../models/game.dart';

class GameApiService {
  static const String _baseUrl = 'https://api.rawg.io/api';

  Future<List<Game>> fetchGames({String query = '', String genre = ''}) async {
    String url = '$_baseUrl/games?key=$rawgApiKey&page_size=20';

    if (query.trim().isNotEmpty) {
      url += '&search=${Uri.encodeQueryComponent(query.trim())}';
    }
    if (genre.trim().isNotEmpty && genre != 'all') {
      url += '&genres=${Uri.encodeQueryComponent(genre.toLowerCase())}';
    }

    final Response response = await get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> decoded = jsonDecode(response.body);
      final List<dynamic> results = decoded['results'] ?? [];
      final List<Game> games = [];

      for (final item in results) {
        games.add(Game.fromJson(item as Map<String, dynamic>));
      }
      return games;
    } else {
      throw Exception('Failed to load games (Status: ${response.statusCode})');
    }
  }

  Future<Game> fetchGameDetails(int gameId) async {
    final String url = '$_baseUrl/games/$gameId?key=$rawgApiKey';
    final Response response = await get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> decoded = jsonDecode(response.body);
      return Game.fromJson(decoded);
    } else {
      throw Exception('Failed to load game details (Status: ${response.statusCode})');
    }
  }
}
