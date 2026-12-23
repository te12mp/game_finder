import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/favorite_game.dart';
import '../models/game.dart';
import '../services/firestore_service.dart';
import 'game_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  String _nextStatus(String current) {
    final int index = FavoriteGame.allowedStatuses.indexOf(current);
    final int nextIndex = (index + 1) % FavoriteGame.allowedStatuses.length;
    return FavoriteGame.allowedStatuses[nextIndex];
  }

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Saved Games'),
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: firestoreService.getUserFavoritesStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text('Error loading favorites: ${snapshot.error}'),
              );
            }

            final docs = snapshot.data?.docs ?? [];
            if (docs.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bookmark_border, size: 64, color: Colors.grey),
                    SizedBox(height: 12),
                    Text(
                      'No saved games yet.',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final doc = docs[index];
                final data = doc.data() as Map<String, dynamic>;
                final FavoriteGame fav = FavoriteGame.fromMap(doc.id, data);

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: fav.backgroundImage.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              fav.backgroundImage,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                            ),
                          )
                        : const CircleAvatar(
                            child: Icon(Icons.videogame_asset),
                          ),
                    title: Text(
                      fav.getTitle(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(fav.summary()),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          onPressed: () {
                            final next = _nextStatus(fav.status);
                            firestoreService.updateFavoriteStatus(
                              fav.docId,
                              next,
                            );
                          },
                          child: Text(fav.status),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            await firestoreService.removeFavorite(fav.docId);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${fav.name} removed from favorites'),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                          ),
                          child: const Icon(Icons.delete, size: 18),
                        ),
                      ],
                    ),
                    onTap: () {
                      final Game game = Game(
                        id: fav.id,
                        name: fav.name,
                        released: fav.released,
                        backgroundImage: fav.backgroundImage,
                        rating: fav.rating,
                        metacritic: fav.metacritic,
                        genres: fav.genres.isNotEmpty
                            ? fav.genres.split(', ')
                            : [],
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GameDetailsScreen(game: game),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
