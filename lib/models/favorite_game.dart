import 'media_item.dart';

class FavoriteGame extends MediaItem {
  static const List<String> allowedStatuses = ['Wishlist', 'Playing', 'Completed'];

  final String docId;
  final int _gameId;
  final String name;
  final String released;
  final double rating;
  final int metacritic;
  final String backgroundImage;
  final String genres;
  final String userEmail;
  String _status;

  FavoriteGame({
    required this.docId,
    required int gameId,
    required this.name,
    required this.released,
    required this.rating,
    required this.metacritic,
    required this.backgroundImage,
    required this.genres,
    required this.userEmail,
    String status = 'Wishlist',
    // ignore: prefer_initializing_formals
  })  : _gameId = gameId,
        _status = allowedStatuses.contains(status) ? status : 'Wishlist';

  @override
  int get id => _gameId;

  String get status => _status;

  void setStatus(String newStatus) {
    if (allowedStatuses.contains(newStatus)) {
      _status = newStatus;
    }
  }

  factory FavoriteGame.fromMap(String docId, Map<String, dynamic> data) {
    return FavoriteGame(
      docId: docId,
      gameId: data['gameId'] ?? 0,
      name: data['name'] ?? 'Unknown Game',
      released: data['released'] ?? 'TBA',
      rating: (data['rating'] is num) ? (data['rating'] as num).toDouble() : 0.0,
      metacritic: data['metacritic'] ?? 0,
      backgroundImage: data['backgroundImage'] ?? '',
      genres: data['genres'] ?? '',
      userEmail: data['userEmail'] ?? '',
      status: data['status'] ?? 'Wishlist',
    );
  }

  @override
  String getTitle() => name;

  @override
  String getSubtitle() => '$_status • ${genres.isNotEmpty ? genres : 'Game'}';

  @override
  String summary() => '$name [$_status] • Rating: $rating/5';
}
