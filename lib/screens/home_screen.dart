import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/game.dart';
import '../services/firestore_service.dart';
import '../services/game_api_service.dart';
import 'favorites_screen.dart';
import 'game_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GameApiService _apiService = GameApiService();
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _searchController = TextEditingController();

  final Map<String, String> _genreSlugs = const {
    'All': '',
    'Action': 'action',
    'RPG': 'role-playing-games-rpg',
    'Adventure': 'adventure',
    'Shooter': 'shooter',
    'Strategy': 'strategy',
    'Indie': 'indie',
  };

  List<Game> _games = [];
  String _selectedGenre = 'All';
  bool _isLoading = true;
  String _errorMessage = '';
  String _userEmail = '';

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _loadGames();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadCurrentUser() {
    final user = _auth.currentUser;
    if (user != null) {
      _userEmail = user.email ?? '';
    }
  }

  Future<void> _loadGames() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final String genreSlug = _genreSlugs[_selectedGenre] ?? '';
      final List<Game> fetched = await _apiService.fetchGames(
        query: _searchController.text,
        genre: genreSlug,
      );
      if (!mounted) return;
      setState(() {
        _games = fetched;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not load games. Check your connection or API key.';
        _isLoading = false;
      });
    }
  }

  Widget _buildGameCard(Game game) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: game.backgroundImage.isNotEmpty
                      ? Image.network(
                          game.backgroundImage,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          color: Colors.grey[800],
                          child: const Center(
                            child: Icon(Icons.videogame_asset, size: 48),
                          ),
                        ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        game.rating.toStringAsFixed(1),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ListTile(
            title: Text(
              game.getTitle(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            subtitle: Text(game.summary()),
            trailing: ElevatedButton(
              onPressed: () async {
                await _firestoreService.addFavorite(game);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${game.name} added to favorites!')),
                );
              },
              child: const Icon(Icons.bookmark_add),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GameDetailsScreen(game: game),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Game Finder'),
            if (_userEmail.isNotEmpty)
              Text(
                _userEmail,
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FavoritesScreen(),
                ),
              );
            },
            child: const Row(
              children: [
                Icon(Icons.bookmarks, size: 18),
                SizedBox(width: 4),
                Text('Saved'),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              _auth.signOut();
            },
            child: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search games (e.g. Witcher, GTA)...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _loadGames,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    child: const Text('Search'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 46,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _genreSlugs.length,
                  itemBuilder: (context, index) {
                    final String genre = _genreSlugs.keys.elementAt(index);
                    final bool isSelected = genre == _selectedGenre;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedGenre = genre;
                          });
                          _loadGames();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSelected
                              ? Colors.deepPurpleAccent
                              : Colors.grey[800],
                          foregroundColor: Colors.white,
                        ),
                        child: Text(genre),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _errorMessage.isNotEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(_errorMessage),
                                const SizedBox(height: 10),
                                ElevatedButton(
                                  onPressed: _loadGames,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        : _games.isEmpty
                            ? const Center(
                                child: Text('No games found. Try another search.'),
                              )
                            : ListView.builder(
                                itemCount: _games.length,
                                itemBuilder: (context, index) {
                                  return _buildGameCard(_games[index]);
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
