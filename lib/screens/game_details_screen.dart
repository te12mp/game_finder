import 'package:flutter/material.dart';
import '../models/game.dart';
import '../services/firestore_service.dart';
import '../services/game_api_service.dart';

class GameDetailsScreen extends StatefulWidget {
  final Game game;

  const GameDetailsScreen({super.key, required this.game});

  @override
  State<GameDetailsScreen> createState() => _GameDetailsScreenState();
}

class _GameDetailsScreenState extends State<GameDetailsScreen> {
  final GameApiService _apiService = GameApiService();
  final FirestoreService _firestoreService = FirestoreService();

  late Game _gameDetails;
  bool _isLoadingDetails = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _gameDetails = widget.game;
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    try {
      final detailed = await _apiService.fetchGameDetails(widget.game.id);
      if (!mounted) return;
      setState(() {
        _gameDetails = Game(
          id: detailed.id,
          name: detailed.name,
          released: detailed.released,
          backgroundImage: detailed.backgroundImage.isNotEmpty
              ? detailed.backgroundImage
              : widget.game.backgroundImage,
          rating: detailed.rating,
          metacritic: detailed.metacritic,
          playtime: detailed.playtime,
          genres: detailed.genres.isNotEmpty
              ? detailed.genres
              : widget.game.genres,
          platforms: detailed.platforms,
          screenshots: widget.game.screenshots,
          description: detailed.description,
        );
        _isLoadingDetails = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingDetails = false;
      });
    }
  }

  Future<void> _saveToFavorites() async {
    setState(() {
      _isSaving = true;
    });
    try {
      await _firestoreService.addFavorite(_gameDetails);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_gameDetails.name} saved to favorites!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_gameDetails.name),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: _gameDetails.backgroundImage.isNotEmpty
                        ? Image.network(
                            _gameDetails.backgroundImage,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            color: Colors.grey[800],
                            child: const Center(
                              child: Icon(Icons.videogame_asset, size: 64),
                            ),
                          ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          _gameDetails.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _gameDetails.formattedHeader(),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _isSaving ? null : _saveToFavorites,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(_isSaving ? 'Saving...' : 'Save to Favorites'),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.5,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStatCard(
                  'Released',
                  _gameDetails.released,
                  Icons.calendar_today,
                  Colors.blueAccent,
                ),
                _buildStatCard(
                  'Rating',
                  '${_gameDetails.rating} / 5',
                  Icons.star,
                  Colors.amber,
                ),
                _buildStatCard(
                  'Metacritic',
                  _gameDetails.metacritic > 0
                      ? '${_gameDetails.metacritic}'
                      : 'N/A',
                  Icons.score,
                  Colors.greenAccent,
                ),
                _buildStatCard(
                  'Playtime',
                  '${_gameDetails.playtime} hrs',
                  Icons.timer,
                  Colors.purpleAccent,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_gameDetails.platforms.isNotEmpty) ...[
              const Text(
                'Platforms',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(_gameDetails.platforms.join(' • ')),
              const SizedBox(height: 16),
            ],
            const Text(
              'About',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (_isLoadingDetails)
              const Center(child: CircularProgressIndicator())
            else
              Text(
                _gameDetails.description.isNotEmpty
                    ? _gameDetails.description
                    : 'No description available for this game.',
              ),
            if (_gameDetails.screenshots.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text(
                'Screenshots',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 140,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _gameDetails.screenshots.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          _gameDetails.screenshots[index],
                          width: 220,
                          height: 140,
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
