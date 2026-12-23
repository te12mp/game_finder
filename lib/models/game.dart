import 'media_item.dart';

class Game extends MediaItem {
  final int _id;
  final String name;
  final String released;
  final String backgroundImage;
  double _rating;
  final int metacritic;
  final int playtime;
  final List<String> genres;
  final List<String> platforms;
  final List<String> screenshots;
  final String description;

  Game({
    required int id,
    required this.name,
    this.released = 'TBA',
    this.backgroundImage = '',
    double rating = 0.0,
    this.metacritic = 0,
    this.playtime = 0,
    this.genres = const [],
    this.platforms = const [],
    this.screenshots = const [],
    this.description = '',
    // ignore: prefer_initializing_formals
  })  : _id = id,
        // ignore: prefer_initializing_formals
        _rating = rating;

  @override
  int get id => _id;

  double get rating => _rating;

  void updateRating(double newRating) {
    if (newRating >= 0.0 && newRating <= 5.0) {
      _rating = newRating;
    }
  }

  factory Game.fromJson(Map<String, dynamic> json) {
    final List<String> parsedGenres = [];
    if (json['genres'] != null) {
      for (final g in json['genres']) {
        if (g['name'] != null) {
          parsedGenres.add(g['name'].toString());
        }
      }
    }

    final List<String> parsedPlatforms = [];
    if (json['platforms'] != null) {
      for (final p in json['platforms']) {
        if (p['platform'] != null && p['platform']['name'] != null) {
          parsedPlatforms.add(p['platform']['name'].toString());
        }
      }
    }

    final List<String> parsedScreenshots = [];
    if (json['short_screenshots'] != null) {
      for (final s in json['short_screenshots']) {
        if (s['image'] != null) {
          parsedScreenshots.add(s['image'].toString());
        }
      }
    }

    return Game(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown Game',
      released: json['released'] ?? 'TBA',
      backgroundImage: json['background_image'] ?? '',
      rating: (json['rating'] is num) ? (json['rating'] as num).toDouble() : 0.0,
      metacritic: json['metacritic'] ?? 0,
      playtime: json['playtime'] ?? 0,
      genres: parsedGenres,
      platforms: parsedPlatforms,
      screenshots: parsedScreenshots,
      description: json['description_raw'] ?? '',
    );
  }

  @override
  String getTitle() => name;

  @override
  String getSubtitle() => genres.isNotEmpty ? genres.join(', ') : 'General';

  @override
  String summary() => '$name • Rating: $_rating/5 • Released: $released';
}
