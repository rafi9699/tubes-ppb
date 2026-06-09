// ════════════════════════════════════════════════════════════
// lib/models/models.dart
// ════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';

class Movie {
  final String id, title, genre, platform, description, posterUrl, duration;
  final Color platformColor;
  final double rating;
  final int year;
  final List<String> tags;
  bool isBookmarked;

  Movie({
    required this.id, required this.title, required this.genre,
    required this.platform, required this.platformColor, required this.rating,
    required this.year, required this.duration, required this.description,
    required this.posterUrl, required this.tags, this.isBookmarked = false,
  });
}

class StreamPlatform {
  final String name, initial;
  final Color color;
  bool isActive;
  StreamPlatform({required this.name, required this.initial, required this.color, this.isActive = true});
}

class MoodOption {
  final String label, emoji, description;
  final Color color;
  const MoodOption({required this.label, required this.emoji, required this.description, required this.color});
}
