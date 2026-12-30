import 'package:material_ui/material_ui.dart';

import '../../domain/entities/book.dart';
import '../../domain/usecases/get_shelf_books.dart';
import '../widgets/book_card.dart';
import '../widgets/section_heading.dart';

class ShelfPage extends StatefulWidget {
  const ShelfPage({required this.getShelfBooks, super.key});

  final GetShelfBooks getShelfBooks;

  @override
  State<ShelfPage> createState() => _ShelfPageState();
}

class _ShelfPageState extends State<ShelfPage> {
  static const _destinations = [
    _Destination('My shelf', Icons.auto_stories_outlined),
    _Destination('Discover', Icons.explore_outlined),
    _Destination('Swaps', Icons.swap_horiz_rounded),
    _Destination('Profile', Icons.person_outline_rounded),
  ];

  late final Future<List<Book>> _booksFuture = widget.getShelfBooks();
  int _selectedDestination = 0;
  String _selectedCategory = 'All books';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final isExtended = constraints.maxWidth >= 1200;

        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                if (isWide) _buildRail(context, extended: isExtended),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1220),
                      child: _selectedDestination == 0
                          ? _buildShelf(context, isWide: isWide)
                          : _buildComingSoon(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedDestination,
                  onDestinationSelected: _selectDestination,
                  destinations: [
                    for (final destination in _destinations)
                      NavigationDestination(
                        icon: Icon(destination.icon),
                        label: destination.label,
                      ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildRail(BuildContext context, {required bool extended}) {
    return NavigationRail(
      selectedIndex: _selectedDestination,
      onDestinationSelected: _selectDestination,
      extended: extended,
      labelType: extended ? null : NavigationRailLabelType.all,
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.auto_stories_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
            if (extended) ...[
              const SizedBox(width: 10),
              Text(
                'ShelfLoop',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ],
        ),
      ),
      destinations: [
        for (final destination in _destinations)
          NavigationRailDestination(
            icon: Icon(destination.icon),
            label: Text(destination.label),
          ),
      ],
    );
  }

  Widget _buildShelf(BuildContext context, {required bool isWide}) {
    final horizontalPadding = isWide ? 36.0 : 20.0;
    final theme = Theme.of(context);

    return FutureBuilder<List<Book>>(
      future: _booksFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('We couldn’t load your shelf. Please try again.'),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final books = snapshot.data!;
        final categories = [
          'All books',
          ...books.map((book) => book.category).toSet(),
        ];
        final filteredBooks = books.where((book) {
          final matchesCategory =
              _selectedCategory == 'All books' ||
              book.category == _selectedCategory;
          final query = _searchQuery.trim().toLowerCase();
          final matchesQuery =
              query.isEmpty ||
              book.title.toLowerCase().contains(query) ||
              book.author.toLowerCase().contains(query);
          return matchesCategory && matchesQuery;
        }).toList();

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            28,
            horizontalPadding,
            36,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(context, isWide: isWide),
              const SizedBox(height: 28),
              Text(
                'Your reading, in a good place.',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'A little progress adds up. Pick up where you left off.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              _buildReadingHighlight(context, books),
              const SizedBox(height: 32),
              SectionHeading(
                title: 'Your shelf',
                actionLabel: 'Add a book',
                onAction: () => _showAddBookMessage(context),
              ),
              const SizedBox(height: 12),
              _buildSearch(context, isWide: isWide),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in categories)
                    FilterChip(
                      label: Text(category),
                      selected: category == _selectedCategory,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              if (filteredBooks.isEmpty)
                _buildEmptySearch(context)
              else
                _buildBookGrid(filteredBooks, isWide: isWide),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context, {required bool isWide}) {
    return Row(
      children: [
        if (!isWide) ...[
          Icon(
            Icons.auto_stories_rounded,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(
            'ShelfLoop',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ] else
          const Spacer(),
        const Spacer(),
        CircleAvatar(
          radius: 21,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Text(
            'A',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReadingHighlight(BuildContext context, List<Book> books) {
    final theme = Theme.of(context);
    final currentBook = books
        .where((book) => book.progress != null)
        .firstOrNull;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [theme.colorScheme.secondary, theme.colorScheme.primary],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 480;
          final bookInfo = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CURRENTLY READING',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.78),
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                currentBook?.title ?? 'Choose your next read',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                currentBook?.author ?? 'Your next chapter is waiting.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.82),
                ),
              ),
            ],
          );
          final progress = Column(
            crossAxisAlignment: compact
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.end,
            children: [
              Text(
                '${((currentBook?.progress ?? 0) * 100).round()}%',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  value: currentBook?.progress ?? 0,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: Colors.white.withValues(alpha: 0.24),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ],
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [bookInfo, const SizedBox(height: 20), progress],
            );
          }
          return Row(
            children: [
              Expanded(child: bookInfo),
              const SizedBox(width: 20),
              progress,
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearch(BuildContext context, {required bool isWide}) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: isWide ? 420 : double.infinity),
      child: TextField(
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: const InputDecoration(
          hintText: 'Search your books',
          prefixIcon: Icon(Icons.search_rounded),
        ),
      ),
    );
  }

  Widget _buildBookGrid(List<Book> books, {required bool isWide}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1050
            ? 5
            : width >= 780
            ? 4
            : width >= 560
            ? 3
            : 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: books.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: width < 380 ? 0.65 : 0.72,
          ),
          itemBuilder: (context, index) => BookCard(book: books[index]),
        );
      },
    );
  }

  Widget _buildEmptySearch(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 42),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 38,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 10),
            Text('No books match that search.'),
          ],
        ),
      ),
    );
  }

  Widget _buildComingSoon(BuildContext context) {
    final destination = _destinations[_selectedDestination];
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              destination.icon,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              destination.label,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'This part of ShelfLoop is ready for your next feature.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  void _selectDestination(int index) {
    setState(() => _selectedDestination = index);
  }

  void _showAddBookMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Book entry is ready to connect to your data source.'),
      ),
    );
  }
}

class _Destination {
  const _Destination(this.label, this.icon);

  final String label;
  final IconData icon;
}
