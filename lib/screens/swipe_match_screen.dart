import 'dart:math';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/movie_service.dart';
import '../services/watchlist_service.dart';
import '../theme/app_theme.dart';
import 'detail_screen.dart';

class SwipeMatchScreen extends StatefulWidget {
  const SwipeMatchScreen({super.key});

  @override
  State<SwipeMatchScreen> createState() => _SwipeMatchScreenState();
}

class _SwipeMatchScreenState extends State<SwipeMatchScreen> with TickerProviderStateMixin {
  List<Movie> _movies = [];
  bool _loading = true;
  int _currentIndex = 0;

  // Swipe animation controllers
  late AnimationController _swipeController;
  late Animation<Offset> _swipeAnimation;
  late Animation<double> _rotateAnimation;
  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _swipeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _swipeAnimation = Tween<Offset>(begin: Offset.zero, end: Offset.zero).animate(_swipeController);
    _rotateAnimation = Tween<double>(begin: 0.0, end: 0.0).animate(_swipeController);
    _loadMovies();
  }

  @override
  void dispose() {
    _swipeController.dispose();
    super.dispose();
  }

  Future<void> _loadMovies() async {
    setState(() => _loading = true);
    
    // Pastikan watchlist cache ter-update
    await WatchlistService.fetchAll();
    final allMovies = await MovieService.getAll();
    
    // Filter film yang belum ada di watchlist
    final unbookmarked = allMovies.where((m) => !WatchlistService.isBookmarked(m.id)).toList();
    
    if (mounted) {
      setState(() {
        _movies = unbookmarked;
        _currentIndex = 0;
        _loading = false;
      });
    }
  }

  void _onPanStart(DragStartDetails details) {
    if (_currentIndex >= _movies.length) return;
    setState(() {
      _isDragging = true;
      _dragOffset = Offset.zero;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_currentIndex >= _movies.length) return;
    setState(() {
      _dragOffset += details.delta;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_currentIndex >= _movies.length) return;
    
    final threshold = MediaQuery.of(context).size.width * 0.35;
    
    if (_dragOffset.dx > threshold) {
      // Swipe Kanan (Like / Bookmark)
      _animateSwipe(const Offset(500, 0), true);
    } else if (_dragOffset.dx < -threshold) {
      // Swipe Kiri (Nope / Skip)
      _animateSwipe(const Offset(-500, 0), false);
    } else {
      // Kembali ke tengah jika tidak melewati batas
      setState(() {
        _isDragging = false;
        _dragOffset = Offset.zero;
      });
    }
  }

  void _animateSwipe(Offset target, bool isLike) {
    final startOffset = _dragOffset;
    _swipeAnimation = Tween<Offset>(
      begin: startOffset,
      end: target,
    ).animate(CurvedAnimation(parent: _swipeController, curve: Curves.easeOut));

    _rotateAnimation = Tween<double>(
      begin: (startOffset.dx / 20) * (pi / 180),
      end: (target.dx / 20) * (pi / 180),
    ).animate(CurvedAnimation(parent: _swipeController, curve: Curves.easeOut));

    _swipeController.forward(from: 0.0).then((_) {
      _swipeFinished(isLike);
    });
  }

  void _swipeFinished(bool isLike) {
    final swipedMovie = _movies[_currentIndex];
    
    setState(() {
      _isDragging = false;
      _dragOffset = Offset.zero;
      _currentIndex++;
    });
    _swipeController.reset();

    if (isLike) {
      // Tambah ke watchlist
      WatchlistService.add(swipedMovie);
      _showMatchDialog(swipedMovie);
    }
  }

  void _swipeManual(bool isLike) {
    if (_currentIndex >= _movies.length || _swipeController.isAnimating) return;
    final target = isLike ? const Offset(500, 0) : const Offset(-500, 0);
    _animateSwipe(target, isLike);
  }

  void _showMatchDialog(Movie movie) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.accent.withOpacity(0.5), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: AppTheme.accent.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 5,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '🎯 It\'s a Match!',
                style: TextStyle(
                  color: AppTheme.accent,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Film ini telah ditambahkan ke Watchlist kamu.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 20),
              
              // Poster preview
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  movie.posterUrl,
                  height: 180,
                  width: 130,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 180,
                    width: 130,
                    color: AppTheme.bgSurface,
                    child: const Icon(Icons.movie_outlined, color: AppTheme.textMuted, size: 40),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              Text(
                movie.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                movie.genre,
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 24),
              
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.textSecondary,
                        side: const BorderSide(color: AppTheme.border),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Lanjut Geser'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailScreen(movie: movie, allMovies: _movies),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Tonton Sekarang'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final hasMovies = _currentIndex < _movies.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Swipe Match'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppTheme.textSecondary),
            onPressed: _loadMovies,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Match Counter / Info
                  if (hasMovies)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        'Pilihan ${_currentIndex + 1} dari ${_movies.length}',
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),

                  // Card Stack
                  Expanded(
                    child: hasMovies
                        ? Stack(
                            clipBehavior: Clip.none,
                            children: List.generate(
                              min(3, _movies.length - _currentIndex),
                              (index) {
                                final actualIndex = _currentIndex + index;
                                final movie = _movies[actualIndex];
                                final isTopCard = index == 0;

                                return _buildCard(movie, isTopCard, size);
                              },
                            ).reversed.toList(),
                          )
                        : _buildEmptyState(),
                  ),

                  const SizedBox(height: 24),

                  // Buttons
                  if (hasMovies) _buildActionButtons(),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }

  Widget _buildCard(Movie movie, bool isTopCard, Size size) {
    final rotation = isTopCard
        ? (_isDragging ? (_dragOffset.dx / 20) * (pi / 180) : _rotateAnimation.value)
        : 0.0;
    
    final translation = isTopCard
        ? (_isDragging ? _dragOffset : _swipeAnimation.value)
        : Offset.zero;

    final scale = isTopCard ? 1.0 : 0.95;

    Widget cardContent = Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Poster
            Image.network(
              movie.posterUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppTheme.bgSurface,
                child: const Center(
                  child: Icon(Icons.movie_outlined, color: AppTheme.textMuted, size: 64),
                ),
              ),
            ),
            
            // Gradient Overlay
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.3, 0.7, 1.0],
                  colors: [
                    Colors.transparent,
                    Colors.black54,
                    AppTheme.bg,
                  ],
                ),
              ),
            ),

            // Content at the bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: movie.platformColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            movie.platform,
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, color: Color(0xFFFFD54F), size: 14),
                            const SizedBox(width: 3),
                            Text(
                              movie.rating.toStringAsFixed(1),
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          '${movie.year} · ${movie.duration}',
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      movie.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      movie.genre,
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      movie.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: movie.tags.take(3).map((tag) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.bgSurface.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.border.withOpacity(0.5)),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.w500),
                        ),
                      )).toList(),
                    ),
                  ],
                ),
              ),
            ),

            // Swipe indicators
            if (isTopCard && _dragOffset.dx != 0) ...[
              // LIKE indicator (moving right)
              if (_dragOffset.dx > 0)
                Positioned(
                  top: 40,
                  left: 30,
                  child: Transform.rotate(
                    angle: -0.2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.accent, width: 3),
                        borderRadius: BorderRadius.circular(12),
                        color: AppTheme.bg.withOpacity(0.8),
                      ),
                      child: const Text(
                        'LIKE',
                        style: TextStyle(
                          color: AppTheme.accent,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              // NOPE indicator (moving left)
              if (_dragOffset.dx < 0)
                Positioned(
                  top: 40,
                  right: 30,
                  child: Transform.rotate(
                    angle: 0.2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.error, width: 3),
                        borderRadius: BorderRadius.circular(12),
                        color: AppTheme.bg.withOpacity(0.8),
                      ),
                      child: const Text(
                        'SKIP',
                        style: TextStyle(
                          color: AppTheme.error,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                ),
            ]
          ],
        ),
      ),
    );

    if (isTopCard) {
      return GestureDetector(
        onPanStart: _onPanStart,
        onPanUpdate: _onPanUpdate,
        onPanEnd: _onPanEnd,
        child: Transform.translate(
          offset: translation,
          child: Transform.rotate(
            angle: rotation,
            child: cardContent,
          ),
        ),
      );
    } else {
      return Transform.scale(
        scale: scale,
        child: cardContent,
      );
    }
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Nope / Skip
        GestureDetector(
          onTap: () => _swipeManual(false),
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.error.withOpacity(0.4)),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.error.withOpacity(0.1),
                  blurRadius: 8,
                  spreadRadius: 1,
                )
              ],
            ),
            child: const Center(
              child: Icon(Icons.close_rounded, color: AppTheme.error, size: 28),
            ),
          ),
        ),
        const SizedBox(width: 32),
        // Like / Bookmark
        GestureDetector(
          onTap: () => _swipeManual(true),
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.accent.withOpacity(0.4)),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accent.withOpacity(0.1),
                  blurRadius: 8,
                  spreadRadius: 1,
                )
              ],
            ),
            child: const Center(
              child: Icon(Icons.bookmark_rounded, color: AppTheme.accent, size: 24),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: AppTheme.bgCard,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.movie_filter_rounded, color: AppTheme.accent, size: 36),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Semua tontonan sudah disaring!',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tidak ada film baru lagi untuk saat ini.\nTambahkan film di panel admin atau reset filter.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loadMovies,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Muat Ulang'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accent,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }
}
