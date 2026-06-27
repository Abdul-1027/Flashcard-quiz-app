// screens/add_edit_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/flashcard_model.dart';
import '../providers/flashcard_provider.dart';
import '../utils/constants.dart';

class AddEditScreen extends StatefulWidget {
  final FlashcardModel? card;
  const AddEditScreen({super.key, this.card});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionCtrl = TextEditingController();
  final _answerCtrl = TextEditingController();
  String _category = AppCategories.categories.first;
  bool _loading = false;

  bool get _isEdit => widget.card != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _questionCtrl.text = widget.card!.question;
      _answerCtrl.text = widget.card!.answer;
      _category = widget.card!.category;
    }
  }

  @override
  void dispose() {
    _questionCtrl.dispose();
    _answerCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final provider = context.read<FlashcardProvider>();

    if (_isEdit) {
      await provider.updateFlashcard(widget.card!.copyWith(
        question: _questionCtrl.text.trim(),
        answer: _answerCtrl.text.trim(),
        category: _category,
      ));
    } else {
      await provider.addFlashcard(
        question: _questionCtrl.text.trim(),
        answer: _answerCtrl.text.trim(),
        category: _category,
      );
    }

    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Flashcard' : 'Add Flashcard'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category
              _label('Category'),
              DropdownButtonFormField<String>(
                value: AppCategories.categories.contains(_category)
                    ? _category
                    : AppCategories.categories.first,
                decoration: _inputDecor('Select a category'),
                items: AppCategories.categories
                    .map((c) => DropdownMenuItem(
                  value: c,
                  child: Row(children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppCategories.getCategoryColor(c),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(c),
                  ]),
                ))
                    .toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 16),

              // Question
              _label('Question'),
              TextFormField(
                controller: _questionCtrl,
                maxLines: 3,
                decoration: _inputDecor('Enter your question here...'),
                validator: (v) =>
                (v == null || v.isEmpty) ? 'Question is required' : null,
              ),
              const SizedBox(height: 16),

              // Answer
              _label('Answer'),
              TextFormField(
                controller: _answerCtrl,
                maxLines: 4,
                decoration: _inputDecor('Enter the answer here...'),
                validator: (v) =>
                (v == null || v.isEmpty) ? 'Answer is required' : null,
              ),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _loading
                      ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                      : Text(
                    _isEdit ? 'Update Card' : 'Add Card',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text,
        style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: AppColors.textPrimary)),
  );

  InputDecoration _inputDecor(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: AppColors.textHint),
    filled: true,
    fillColor: Colors.white,
    contentPadding:
    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border)),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border)),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5)),
    errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red)),
  );
}