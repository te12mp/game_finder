import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/game.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> addFavorite(Game game, {String status = 'Wishlist'}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _db.collection('favorites').add({
      'gameId': game.id,
      'name': game.name,
      'released': game.released,
      'rating': game.rating,
      'metacritic': game.metacritic,
      'backgroundImage': game.backgroundImage,
      'genres': game.genres.join(', '),
      'status': status,
      'userEmail': user.email ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateFavoriteStatus(String docId, String newStatus) async {
    await _db.collection('favorites').doc(docId).update({
      'status': newStatus,
    });
  }

  Future<void> removeFavorite(String docId) async {
    await _db.collection('favorites').doc(docId).delete();
  }

  Stream<QuerySnapshot> getUserFavoritesStream() {
    final email = _auth.currentUser?.email ?? '';
    return _db
        .collection('favorites')
        .where('userEmail', isEqualTo: email)
        .snapshots();
  }
}
