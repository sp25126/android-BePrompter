import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../data/mock_data.dart';
import '../models/prompt_post.dart';
import 'components/tap_feedback.dart';

class SearchOverlay extends ConsumerStatefulWidget {
  const SearchOverlay({super.key});

  @override
  ConsumerState<SearchOverlay> createState() => _SearchOverlayState();
}

class _SearchOverlayState extends ConsumerState<SearchOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  final TextEditingController _searchController = TextEditingController();
  List<PromptPost> _results = [];
  bool _isSearching = false;

  final List<String> _recentSearches = [
    'Character design',
    'Midjourney v6 styles',
    'GPT-4 coding',
    'Hyper-realistic portraits',
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _results = [];
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _results = MockData.prompts.where((p) => 
        p.title.toLowerCase().contains(query.toLowerCase()) ||
        p.tags.any((t) => t.toLowerCase().contains(query.toLowerCase()))
      ).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeDataProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FadeTransition(
        opacity: _fadeController,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            color: theme.background.withOpacity(0.85),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(theme),
                  const SizedBox(height: 32),
                  _buildSearchBar(theme),
                  const SizedBox(height: 40),
                  Expanded(
                    child: _isSearching ? _buildResultsList(theme) : _buildRecentSearches(theme),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'SEARCH',
          style: GoogleFonts.syne(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: theme.textPrimary,
            letterSpacing: 2,
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.close_rounded, color: theme.textPrimary, size: 28),
        ),
      ],
    );
  }

  Widget _buildSearchBar(AppThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.border),
        boxShadow: [
          BoxShadow(color: theme.accent.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 4)),
        ],
      ),
      child: TextField(
        controller: _searchController,
        autofocus: true,
        style: GoogleFonts.inter(color: theme.textPrimary, fontSize: 16),
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          icon: Icon(Icons.search_rounded, color: theme.accent),
          hintText: 'Search prompts, tags, or creators...',
          hintStyle: GoogleFonts.inter(color: theme.textSecondary.withOpacity(0.5)),
          border: InputBorder.none,
          suffixIcon: _searchController.text.isNotEmpty 
            ? IconButton(
                icon: Icon(Icons.clear_rounded, color: theme.textSecondary, size: 18),
                onPressed: () {
                  _searchController.clear();
                  _onSearchChanged('');
                },
              )
            : null,
        ),
      ),
    );
  }

  Widget _buildRecentSearches(AppThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'RECENT SEARCHES',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: theme.textSecondary.withOpacity(0.5),
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _recentSearches.map((search) => _buildRecentTag(theme, search)).toList(),
        ),
        const SizedBox(height: 48),
        _buildQuickCategories(theme),
      ],
    );
  }

  Widget _buildRecentTag(AppThemeData theme, String text) {
    return TapFeedback(
      onTap: () {
        _searchController.text = text;
        _onSearchChanged(text);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: theme.surfaceVariant,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: theme.border),
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(fontSize: 13, color: theme.textPrimary, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildQuickCategories(AppThemeData theme) {
    final categories = ['Midjourney', 'ChatGPT', 'DALL-E', 'Stable Diffusion', 'Claude'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'QUICK CATEGORIES',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: theme.textSecondary.withOpacity(0.5),
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) => _buildCategoryTile(theme, categories[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTile(AppThemeData theme, String name) {
    return TapFeedback(
      onTap: () {
        _searchController.text = name;
        _onSearchChanged(name);
      },
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [theme.surface, theme.background],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.border),
        ),
        child: Center(
          child: Text(
            name,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: theme.textSecondary),
          ),
        ),
      ),
    );
  }

  Widget _buildResultsList(AppThemeData theme) {
    if (_results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 64, color: theme.textSecondary.withOpacity(0.2)),
            const SizedBox(height: 16),
            Text('No results found for "${_searchController.text}"', style: TextStyle(color: theme.textSecondary)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final result = _results[index];
        return TapFeedback(
          onTap: () {
            context.push('/prompt/${result.id}');
            Navigator.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.surface.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.border),
            ),
            child: Row(
              children: [
                Icon(Icons.text_snippet_outlined, color: theme.accent),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(result.title, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: theme.textPrimary)),
                      Text('${result.likesCount} likes • ${result.authorName}', style: TextStyle(fontSize: 12, color: theme.textSecondary)),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: theme.textSecondary),
              ],
            ),
          ),
        );
      },
    );
  }
}

void showSearchOverlay(BuildContext context) {
  showGeneralPage(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Search',
    pageBuilder: (context, _, __) => const SearchOverlay(),
  );
}

void showGeneralPage({
  required BuildContext context,
  required bool barrierDismissible,
  required String barrierLabel,
  required Widget Function(BuildContext, Animation<double>, Animation<double>) pageBuilder,
}) {
  Navigator.of(context).push(
    PageRouteBuilder(
      opaque: false,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: Colors.black54,
      pageBuilder: pageBuilder,
    ),
  );
}
