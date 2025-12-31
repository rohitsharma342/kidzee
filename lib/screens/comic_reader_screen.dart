import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:photo_view/photo_view.dart';
import '../config/theme.dart';
import '../data/models/comic_model.dart';
import '../controllers/comic_controller.dart';
import '../controllers/auth_controller.dart';

class ComicReaderScreen extends StatefulWidget {
  final ComicModel comic;

  const ComicReaderScreen({super.key, required this.comic});

  @override
  State<ComicReaderScreen> createState() => _ComicReaderScreenState();
}

class _ComicReaderScreenState extends State<ComicReaderScreen> {
  late PageController _pageController;
  int _currentPage = 0;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    final comicController = Provider.of<ComicController>(context, listen: false);
    final bookmarkedPage = comicController.getBookmarkedPage(widget.comic.id);
    _currentPage = bookmarkedPage ?? 0;
    _pageController = PageController(initialPage: _currentPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  void _goToNextPage() {
    if (_currentPage < widget.comic.pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToPreviousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _shareComic() {
    Share.share(
      'Check out "${widget.comic.title}" on Kidzee! 📚\n\nLearn through fun educational comics!',
    );
  }

  void _toggleBookmark() {
    final comicController = Provider.of<ComicController>(context, listen: false);
    if (comicController.isPageBookmarked(widget.comic.id, _currentPage)) {
      comicController.removeBookmark(widget.comic.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bookmark removed'),
          duration: Duration(seconds: 1),
        ),
      );
    } else {
      comicController.bookmarkPage(widget.comic.id, _currentPage);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Page ${_currentPage + 1} bookmarked'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _toggleSaved() {
    final authController = Provider.of<AuthController>(context, listen: false);
    if (authController.isComicSaved(widget.comic.id)) {
      authController.removeSavedComic(widget.comic.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Removed from saved'),
          duration: Duration(seconds: 1),
        ),
      );
    } else {
      authController.addSavedComic(widget.comic.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Added to saved'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleControls,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemCount: widget.comic.pages.length,
              itemBuilder: (context, index) {
                return PhotoView(
                  imageProvider: CachedNetworkImageProvider(widget.comic.pages[index]),
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: PhotoViewComputedScale.covered * 3,
                  initialScale: PhotoViewComputedScale.contained,
                  backgroundDecoration: const BoxDecoration(color: Colors.black),
                  loadingBuilder: (context, event) => Center(
                    child: CircularProgressIndicator(
                      value: event == null
                          ? null
                          : event.cumulativeBytesLoaded / (event.expectedTotalBytes ?? 1),
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: Colors.white54,
                          size: 48,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Failed to load page',
                          style: TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            if (_showControls) ...[              AnimatedOpacity(
                opacity: _showControls ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.7),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.3],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  widget.comic.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'Page ${_currentPage + 1} of ${widget.comic.pages.length}',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Consumer<AuthController>(
                            builder: (context, auth, _) {
                              final isSaved = auth.isComicSaved(widget.comic.id);
                              return IconButton(
                                onPressed: _toggleSaved,
                                icon: Icon(
                                  isSaved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                                  color: isSaved ? AppTheme.primaryColor : Colors.white,
                                ),
                              );
                            },
                          ),
                          IconButton(
                            onPressed: _shareComic,
                            icon: const Icon(
                              Icons.share_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: AnimatedOpacity(
                  opacity: _showControls ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.8),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Column(
                        children: [
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: AppTheme.primaryColor,
                              inactiveTrackColor: Colors.white24,
                              thumbColor: AppTheme.primaryColor,
                              overlayColor: AppTheme.primaryColor.withOpacity(0.2),
                              trackHeight: 4,
                            ),
                            child: Slider(
                              value: _currentPage.toDouble(),
                              min: 0,
                              max: (widget.comic.pages.length - 1).toDouble(),
                              divisions: widget.comic.pages.length - 1,
                              onChanged: (value) {
                                _pageController.jumpToPage(value.toInt());
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildControlButton(
                                icon: Icons.navigate_before_rounded,
                                label: 'Previous',
                                onPressed: _currentPage > 0 ? _goToPreviousPage : null,
                              ),
                              Consumer<ComicController>(
                                builder: (context, comics, _) {
                                  final isBookmarked = comics.isPageBookmarked(
                                    widget.comic.id,
                                    _currentPage,
                                  );
                                  return _buildControlButton(
                                    icon: isBookmarked
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_add_outlined,
                                    label: isBookmarked ? 'Bookmarked' : 'Bookmark',
                                    onPressed: _toggleBookmark,
                                    isActive: isBookmarked,
                                  );
                                },
                              ),
                              _buildControlButton(
                                icon: Icons.navigate_next_rounded,
                                label: 'Next',
                                onPressed: _currentPage < widget.comic.pages.length - 1
                                    ? _goToNextPage
                                    : null,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    VoidCallback? onPressed,
    bool isActive = false,
  }) {
    final isEnabled = onPressed != null;
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive
                  ? AppTheme.primaryColor
                  : isEnabled
                      ? Colors.white
                      : Colors.white38,
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive
                    ? AppTheme.primaryColor
                    : isEnabled
                        ? Colors.white70
                        : Colors.white38,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}