# Game Finder

A Flutter mobile application for discovering video games, exploring game details, and saving personal favorites in real time.

## Project Idea

Finding the right video game across thousands of releases can be overwhelming. **Game Finder** solves this by allowing users to browse popular titles, search by name, filter by genre, view detailed stats (rating, Metacritic score, playtime, platforms, screenshots), and save games to a personal cloud-synced list with play status tracking (`Wishlist`, `Playing`, `Completed`).

## Main Features

- **User Authentication (Firebase Auth):**
  - Sign up and sign in with Email & Password
  - Password reset via `sendPasswordResetEmail()`
  - Persistent login session using `StreamBuilder<User?>` and `authStateChanges()`
- **Real-Time Game Discovery (RAWG API):**
  - Browse top games, search by title, and filter by genre (`All`, `Action`, `RPG`, `Adventure`, `Shooter`, `Strategy`, `Indie`)
  - View full game details, stats grid, platforms, description, and screenshots
- **Personal Favorites & Status Tracking (Cloud Firestore):**
  - Save games to Cloud Firestore (`favorites` collection)
  - Real-time updates via `StreamBuilder<QuerySnapshot>`
  - Cycle play status (`Wishlist` → `Playing` → `Completed`) and delete saved games

## Database Integration

The application uses **Firebase Authentication** and **Cloud Firestore**:
- Collection: `favorites`
- Document fields: `gameId`, `name`, `released`, `rating`, `metacritic`, `backgroundImage`, `genres`, `status`, `userEmail`, `createdAt` (`FieldValue.serverTimestamp()`)
- Security rules (`firestore.rules`) restrict read, create, update, and delete operations to authenticated users accessing their own `userEmail` records.

## API Integration

The application connects to the **RAWG Video Games Database REST API** (`https://api.rawg.io/api`) using the `http` package and `dart:convert` (`jsonDecode`):
- `GET /api/games` — fetch, search, and filter games by genre
- `GET /api/games/{id}` — fetch detailed game metadata and description

## Object-Oriented Programming (OOP) Structure

- **Abstraction (`lib/models/media_item.dart`):** `abstract class MediaItem` defines the contract (`id`, `getTitle()`, `getSubtitle()`, `summary()`) and shared `formattedHeader()` method.
- **Inheritance & Polymorphism (`lib/models/game.dart`, `lib/models/favorite_game.dart`):** Both `Game` and `FavoriteGame` extend `MediaItem` and `@override` `getTitle()`, `getSubtitle()`, and `summary()` with their own behavior.
- **Encapsulation:** `Game` keeps `_id` and `_rating` private with controlled access (`updateRating()` validates `0.0 <= newRating <= 5.0`), and `FavoriteGame` keeps `_gameId` and `_status` private with `setStatus()` validating allowed statuses.
- **Constructors:** Named constructors with `required` and default parameters, plus `factory` constructors (`Game.fromJson`, `FavoriteGame.fromMap`).

## Setup Instructions

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```
2. **Run the app:**
   ```bash
   flutter run
   ```
