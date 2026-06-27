// screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/flashcard_provider.dart';
import '../utils/constants.dart';
import 'add_edit_screen.dart';
import 'all_cards_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _flipAnim;
  bool _isFrontVisible = true;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _flipAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FlashcardProvider>().loadFlashcards();
    });
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _toggleAnswer(FlashcardProvider provider) {
    if (_isFrontVisible) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
    _isFrontVisible = !_isFrontVisible;
    provider.toggleAnswer();
  }

  void _nextCard(FlashcardProvider provider) {
    _flipController.reset();
    _isFrontVisible = true;
    provider.nextCard();
  }

  void _prevCard(FlashcardProvider provider) {
    _flipController.reset();
    _isFrontVisible = true;
    provider.previousCard();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FlashcardProvider>();
    final card = provider.currentCard;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Flashcard Quiz',
            style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: const Icon(Icons.shuffle),
            onPressed: () {
              _flipController.reset();
              _isFrontVisible = true;
              provider.shuffleCards();
            },
            tooltip: 'Shuffle',
          ),
          IconButton(
            icon: const Icon(Icons.list_alt),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AllCardsScreen())),
            tooltip: 'All Cards',
          ),
        ],
      ),
      body: provider.flashcards.isEmpty
          ? _buildEmpty(context)
          : Column(
        children: [
          // Category filter
          _buildCategoryFilter(provider),

          // Progress
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 24, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Card ${provider.totalCards == 0 ? 0 : provider.currentIndex + 1} of ${provider.totalCards}',
                  style: TextStyle(
                      color: AppColors.textSecondary, fontSize: 14),
                ),
                Text(
                  card?.category ?? '',
                  style: TextStyle(
                      color: AppCategories.getCategoryColor(
                          card?.category ?? ''),
                      fontSize: 13,
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),

          // Progress bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: provider.totalCards == 0
                    ? 0
                    : (provider.currentIndex + 1) /
                    provider.totalCards,
                minHeight: 6,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation(
                    AppColors.primary),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Flashcard
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: card == null
                  ? const Center(
                  child: Text('No cards in this category'))
                  : GestureDetector(
                onTap: () => _toggleAnswer(provider),
                child: AnimatedBuilder(
                  animation: _flipAnim,
                  builder: (context, child) {
                    final angle = _flipAnim.value * 3.14159;
                    final isFront = _flipAnim.value < 0.5;
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(angle),
                      child: isFront
                          ? _buildCardFace(
                        label: 'QUESTION',
                        text: card.question,
                        color: AppColors.primary,
                        icon: Icons.help_outline,
                      )
                          : Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..rotateY(3.14159),
                        child: _buildCardFace(
                          label: 'ANSWER',
                          text: card.answer,
                          color: AppColors.success,
                          icon: Icons.lightbulb_outline,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Tap hint
          Text(
            'Tap card to ${provider.showAnswer ? "hide" : "show"} answer',
            style: TextStyle(
                color: AppColors.textHint, fontSize: 13),
          ),

          const SizedBox(height: 20),

          // Show Answer button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => _toggleAnswer(provider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: provider.showAnswer
                      ? AppColors.success
                      : AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: Icon(provider.showAnswer
                    ? Icons.visibility_off
                    : Icons.visibility),
                label: Text(
                  provider.showAnswer ? 'Hide Answer' : 'Show Answer',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Navigation buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _prevCard(provider),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Previous'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _nextCard(provider),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AddEditScreen())),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildCardFace({
    required String label,
    required String text,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(80), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(30),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1)),
            ]),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter(FlashcardProvider provider) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        scrollDirection: Axis.horizontal,
        itemCount: provider.categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = provider.categories[i];
          final active = provider.selectedCategory == cat ||
              (cat == 'All' && provider.selectedCategory == null);
          return FilterChip(
            label: Text(cat,
                style: TextStyle(
                    fontSize: 12,
                    color: active ? Colors.white : AppColors.textSecondary,
                    fontWeight: active ? FontWeight.w600 : FontWeight.normal)),
            selected: active,
            onSelected: (_) =>
                provider.setCategory(cat == 'All' ? null : cat),
            backgroundColor: Colors.white,
            selectedColor: AppColors.primary,
            side: BorderSide(
                color: active ? AppColors.primary : AppColors.border),
            showCheckmark: false,
          );
        },
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.style_outlined, size: 80, color: AppColors.textHint),
          const SizedBox(height: 16),
          Text('No flashcards yet',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text('Tap + to add your first card',
              style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AddEditScreen())),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            icon: const Icon(Icons.add),
            label: const Text('Add Flashcard'),
          ),
        ],
      ),
    );
  }
}