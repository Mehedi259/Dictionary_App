import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dictionary_app/controllers/word_controller.dart';
import 'package:dictionary_app/models/word_model.dart';
import 'package:dictionary_app/ui/themes/app_theme.dart';
import 'package:dictionary_app/ui/screens/word_details/word_details_screen.dart';
import 'package:dictionary_app/ui/screens/custom_words/add_word_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              _buildTabBar(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _WordListTab(listName: 'SAT'),
                    _WordListTab(listName: 'SHSAT'),
                    _CustomWordsTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Explore', style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 4),
          Text('Browse word lists & custom words', style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorPadding: const EdgeInsets.all(4),
          labelColor: Colors.white,
          unselectedLabelColor: AppTheme.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
          dividerColor: Colors.transparent,
          tabs: const [
            Tab(text: 'SAT'),
            Tab(text: 'SHSAT'),
            Tab(text: 'My Words'),
          ],
        ),
      ),
    );
  }
}

class _WordListTab extends StatelessWidget {
  final String listName;
  const _WordListTab({required this.listName});

  @override
  Widget build(BuildContext context) {
    return Consumer<WordController>(
      builder: (context, controller, _) {
        final words = listName == 'SAT' ? controller.satWords : controller.shsatWords;

        if (words.isEmpty) {
          return _EmptyListState(
            icon: listName == 'SAT' ? Icons.menu_book_rounded : Icons.school_rounded,
            message: 'No $listName words yet.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
          physics: const BouncingScrollPhysics(),
          itemCount: words.length,
          itemBuilder: (context, index) {
            return _ExploreWordTile(word: words[index], index: index);
          },
        );
      },
    );
  }
}

class _CustomWordsTab extends StatelessWidget {
  const _CustomWordsTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<WordController>(
      builder: (context, controller, _) {
        final words = controller.customWords;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${words.length} custom word${words.length != 1 ? 's' : ''}',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(AppTheme.slideUpRoute(const AddWordScreen()));
                    },
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add New'),
                    style: TextButton.styleFrom(foregroundColor: AppTheme.primaryColor),
                  ),
                ],
              ),
            ),
            Expanded(
              child: words.isEmpty
                  ? _EmptyListState(
                      icon: Icons.bookmark_add_outlined,
                      message: 'Add your own custom words\nto build a personal vocabulary list.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
                      physics: const BouncingScrollPhysics(),
                      itemCount: words.length,
                      itemBuilder: (context, index) {
                        return _ExploreWordTile(
                          word: words[index],
                          index: index,
                          showActions: true,
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _ExploreWordTile extends StatefulWidget {
  final WordModel word;
  final int index;
  final bool showActions;

  const _ExploreWordTile({
    required this.word,
    required this.index,
    this.showActions = false,
  });

  @override
  State<_ExploreWordTile> createState() => _ExploreWordTileState();
}

class _ExploreWordTileState extends State<_ExploreWordTile> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _slideAnim = Tween<Offset>(begin: const Offset(0.08, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);

    Future.delayed(Duration(milliseconds: widget.index * 50), () {
      if (mounted) _animController.forward();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Word'),
        content: Text('Are you sure you want to delete "${widget.word.word}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<WordController>().deleteWord(widget.word);
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                Navigator.of(context).push(AppTheme.slideUpRoute(WordDetailsScreen(word: widget.word)));
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade100, width: 1.5),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.word.word,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.word.partOfSpeech.toLowerCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.word.meaning,
                            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (widget.showActions) ...[
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: AppTheme.textSecondary, size: 20),
                        onPressed: () {
                          Navigator.of(context).push(AppTheme.slideUpRoute(
                            AddWordScreen(wordToEdit: widget.word),
                          ));
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.errorColor, size: 20),
                        onPressed: () => _confirmDelete(context),
                      ),
                    ] else
                      const Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyListState extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyListState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutBack,
              builder: (context, v, child) => Transform.scale(scale: v, child: child),
              child: Icon(icon, size: 80, color: AppTheme.textSecondary.withValues(alpha: 0.3)),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 15),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
