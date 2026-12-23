import 'package:flutter_test/flutter_test.dart';
import 'package:game_finder/models/favorite_game.dart';
import 'package:game_finder/models/game.dart';
import 'package:game_finder/models/media_item.dart';

void main() {
  test('Game.fromJson parses API response and enforces encapsulation', () {
    final game = Game.fromJson({
      'id': 3498,
      'name': 'Grand Theft Auto V',
      'released': '2013-09-17',
      'rating': 4.47,
      'metacritic': 92,
      'playtime': 74,
      'genres': [
        {'name': 'Action'},
      ],
    });

    expect(game.id, 3498);
    expect(game.getTitle(), 'Grand Theft Auto V');
    expect(game.getSubtitle(), 'Action');
    expect(game.rating, 4.47);

    game.updateRating(9.9);
    expect(game.rating, 4.47);

    game.updateRating(4.8);
    expect(game.rating, 4.8);
  });

  test('Polymorphism works across Game and FavoriteGame via MediaItem', () {
    final List<MediaItem> items = [
      Game(id: 1, name: 'Hades', genres: ['Indie', 'RPG'], rating: 4.5),
      FavoriteGame(
        docId: 'doc1',
        gameId: 2,
        name: 'Celeste',
        released: '2018-01-25',
        rating: 4.6,
        metacritic: 92,
        backgroundImage: '',
        genres: 'Indie',
        userEmail: 'test@example.com',
        status: 'Playing',
      ),
    ];

    expect(items[0].getTitle(), 'Hades');
    expect(items[1].getSubtitle(), 'Playing • Indie');
  });
}
