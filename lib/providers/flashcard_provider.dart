// providers/flashcard_provider.dart

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/flashcard_model.dart';
import '../database/database_helper.dart';

class FlashcardProvider with ChangeNotifier {
  final _db = DatabaseHelper();
  final _uuid = const Uuid();

  List<FlashcardModel> _flashcards = [];
  int _currentIndex = 0;
  bool _showAnswer = false;
  String? _selectedCategory;

  List<FlashcardModel> get flashcards => _filteredCards;
  int get currentIndex => _currentIndex;
  bool get showAnswer => _showAnswer;
  String? get selectedCategory => _selectedCategory;
  bool get isLoading => _flashcards.isEmpty;

  List<FlashcardModel> get _filteredCards {
    if (_selectedCategory == null || _selectedCategory == 'All') {
      return _flashcards;
    }
    return _flashcards
        .where((c) => c.category == _selectedCategory)
        .toList();
  }

  FlashcardModel? get currentCard {
    if (_filteredCards.isEmpty) return null;
    if (_currentIndex >= _filteredCards.length) _currentIndex = 0;
    return _filteredCards[_currentIndex];
  }

  int get totalCards => _filteredCards.length;

  List<String> get categories {
    final cats = _flashcards.map((c) => c.category).toSet().toList();
    cats.sort();
    return ['All', ...cats];
  }

  Future<void> loadFlashcards() async {
    _flashcards = await _db.getAllFlashcards();
    _currentIndex = 0;
    _showAnswer = false;
    notifyListeners();
  }

  void toggleAnswer() {
    _showAnswer = !_showAnswer;
    notifyListeners();
  }

  void nextCard() {
    if (_filteredCards.isEmpty) return;
    _currentIndex = (_currentIndex + 1) % _filteredCards.length;
    _showAnswer = false;
    notifyListeners();
  }

  void previousCard() {
    if (_filteredCards.isEmpty) return;
    _currentIndex =
        (_currentIndex - 1 + _filteredCards.length) % _filteredCards.length;
    _showAnswer = false;
    notifyListeners();
  }

  void setCategory(String? category) {
    _selectedCategory = category;
    _currentIndex = 0;
    _showAnswer = false;
    notifyListeners();
  }

  Future<void> addFlashcard({
    required String question,
    required String answer,
    required String category,
  }) async {
    final card = FlashcardModel(
      id: _uuid.v4(),
      question: question,
      answer: answer,
      category: category,
    );
    await _db.insertFlashcard(card);
    await loadFlashcards();
  }

  Future<void> updateFlashcard(FlashcardModel updated) async {
    await _db.updateFlashcard(updated);
    await loadFlashcards();
  }

  Future<void> deleteFlashcard(String id) async {
    await _db.deleteFlashcard(id);
    if (_currentIndex >= _filteredCards.length - 1 && _currentIndex > 0) {
      _currentIndex--;
    }
    await loadFlashcards();
  }

  void shuffleCards() {
    _flashcards.shuffle();
    _currentIndex = 0;
    _showAnswer = false;
    notifyListeners();
  }
}