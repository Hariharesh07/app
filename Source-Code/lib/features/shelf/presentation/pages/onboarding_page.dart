import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/shelfloop_logo.dart';
import '../../domain/usecases/get_shelf_books.dart';
import 'shelf_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({required this.getShelfBooks, super.key});

  final GetShelfBooks getShelfBooks;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _slides = [
    _OnboardingSlide(
      eyebrow: 'YOUR NEXT CHAPTER',
      title: 'Make room for good reads.',
      description: 'Bring the books you love into one calm, colorful space that feels like yours.',
      icon: Icons.auto_stories_rounded,
      accent: Color(0xFF2874B8),
    ),
    _OnboardingSlide(
      eyebrow: 'KEEP YOUR MOMENTUM',
      title: 'Little pages. Big progress.',
      description: 'Keep track of what you are reading and pick up right where you left off.',
      icon: Icons.local_library_rounded,
      accent: Color(0xFF397B5C),
    ),
    _OnboardingSlide(
      eyebrow: 'PASS THE STORY ON',
      title: 'Good books go around.',
      description: 'Discover new favorites and make sharing your next great read feel effortless.',
      icon: Icons.loop_rounded,
      accent: Color(0xFF568C6A),
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;

  bool get _isLastPage => _currentPage == _slides.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      const ShelfLoopLogo(size: 42),
                      const SizedBox(width: 11),
                      Text(
                        'ShelfLoop',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _openShelf,
                        child: const Text('Skip'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      onPageChanged: (page) => setState(() {
                        _currentPage = page;
                      }),
                      itemBuilder: (context, index) =>
                          _buildSlide(context, _slides[index]),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      SizedBox(
                        width: 48,
                        child: _currentPage == 0
                            ? const SizedBox.shrink()
                            : IconButton(
                                tooltip: 'Previous page',
                                onPressed: _previousPage,
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var index = 0; index < _slides.length; index++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOutCubic,
                                width: index == _currentPage ? 24 : 8,
                                height: 8,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: index == _currentPage
                                      ? theme.colorScheme.secondary
                                      : theme.colorScheme.outlineVariant,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      onPressed: _isLastPage ? _openShelf : _nextPage,
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(17),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_isLastPage ? 'Start my shelf' : 'Continue'),
                          const SizedBox(width: 8),
                          Icon(
                            _isLastPage
                                ? Icons.auto_stories_rounded
                                : Icons.arrow_forward_rounded,
                            size: 19,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSlide(BuildContext context, _OnboardingSlide slide) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 20),
      child: Column(
        children: [
          Container(
            height: 230,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  slide.accent.withValues(alpha: 0.12),
                  theme.colorScheme.tertiary.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 28,
                  right: 34,
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 26,
                    color: slide.accent.withValues(alpha: 0.5),
                  ),
                ),
                Positioned(
                  bottom: 30,
                  left: 36,
                  child: Icon(
                    Icons.circle,
                    size: 13,
                    color: theme.colorScheme.tertiary.withValues(alpha: 0.65),
                  ),
                ),
                Container(
                  width: 138,
                  height: 138,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: slide.accent.withValues(alpha: 0.14),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Icon(slide.icon, size: 66, color: slide.accent),
                ),
                Positioned(
                  right: 54,
                  bottom: 43,
                  child: const ShelfLoopLogo(size: 46),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Text(
            slide.eyebrow,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.secondary,
              letterSpacing: 1.3,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Text(
              slide.description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeInOutCubic,
    );
  }

  void _previousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeInOutCubic,
    );
  }

  void _openShelf() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) => ShelfPage(getShelfBooks: widget.getShelfBooks),
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
  });

  final String eyebrow;
  final String title;
  final String description;
  final IconData icon;
  final Color accent;
}
