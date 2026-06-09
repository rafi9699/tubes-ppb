import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

// ── Platform badge ─────────────────────────────────────────────────────────
class PlatformBadge extends StatelessWidget {
  final String name;
  final Color color;
  final bool small;
  const PlatformBadge({super.key, required this.name, required this.color, this.small = false});
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: small ? 8 : 10, vertical: small ? 3 : 5),
    decoration: BoxDecoration(
      color: color.withOpacity(0.15),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.4), width: 0.5),
    ),
    child: Text(name, style: TextStyle(color: color, fontSize: small ? 10 : 12, fontWeight: FontWeight.w600)),
  );
}

// ── Rating chip ────────────────────────────────────────────────────────────
class RatingChip extends StatelessWidget {
  final double rating;
  const RatingChip({super.key, required this.rating});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.star_rounded, color: Color(0xFFFFD54F), size: 13),
      const SizedBox(width: 3),
      Text(rating.toStringAsFixed(1), style: const TextStyle(color: AppTheme.textPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
    ],
  );
}

// ── Tag chip ───────────────────────────────────────────────────────────────
class TagChip extends StatelessWidget {
  final String label;
  const TagChip({super.key, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: AppTheme.bgSurface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppTheme.border),
    ),
    child: Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.w500)),
  );
}

// ── Vertical card ──────────────────────────────────────────────────────────
class MovieCardVertical extends StatelessWidget {
  final Movie movie;
  final VoidCallback? onTap;
  const MovieCardVertical({super.key, required this.movie, this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 138,
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            child: Stack(
              children: [
                Image.network(movie.posterUrl, height: 188, width: double.infinity, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(height: 188, color: AppTheme.bgSurface,
                    child: const Center(child: Icon(Icons.movie_outlined, color: AppTheme.textMuted, size: 32)))),
                Positioned(top: 8, right: 8,
                  child: PlatformBadge(name: movie.platform, color: movie.platformColor, small: true)),
                if (movie.isBookmarked)
                  const Positioned(top: 8, left: 8,
                    child: Icon(Icons.bookmark_rounded, color: AppTheme.accent, size: 16)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(movie.title, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 3),
                Text(movie.genre, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RatingChip(rating: movie.rating),
                    Text(movie.duration, style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

// ── Horizontal card ────────────────────────────────────────────────────────
class MovieCardHorizontal extends StatelessWidget {
  final Movie movie;
  final VoidCallback? onTap;
  const MovieCardHorizontal({super.key, required this.movie, this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(movie.posterUrl, width: 70, height: 94, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(width: 70, height: 94, color: AppTheme.bgSurface,
                child: const Icon(Icons.movie_outlined, color: AppTheme.textMuted))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(movie.title, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  if (movie.isBookmarked) const Icon(Icons.bookmark_rounded, color: AppTheme.accent, size: 15),
                ]),
                const SizedBox(height: 3),
                Text(movie.genre, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                const SizedBox(height: 7),
                Row(children: [
                  PlatformBadge(name: movie.platform, color: movie.platformColor, small: true),
                  const SizedBox(width: 8),
                  RatingChip(rating: movie.rating),
                  const SizedBox(width: 8),
                  Text(movie.duration, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                ]),
                const SizedBox(height: 7),
                Text(movie.description, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12, height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
