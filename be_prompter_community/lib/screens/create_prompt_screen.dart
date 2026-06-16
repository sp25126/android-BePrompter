import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../models/prompt_post.dart';
import '../widgets/components/bp_send_button.dart';

class CreatePromptScreen extends StatefulWidget {
  const CreatePromptScreen({super.key});

  @override
  State<CreatePromptScreen> createState() => _CreatePromptScreenState();
}

class _CreatePromptScreenState extends State<CreatePromptScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _tagController = TextEditingController();
  
  AiModel _selectedModel = AiModel.gpt4;
  Category _selectedCategory = Category.coding;
  final List<String> _tags = [];
  bool _isPosting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _addTag(String tag) {
    final clean = tag.trim().replaceAll('#', '');
    if (clean.isNotEmpty && !_tags.contains(clean)) {
      setState(() {
        _tags.add(clean);
        _tagController.clear();
      });
      HapticFeedback.lightImpact();
    }
  }

  Future<void> _postPrompt() async {
    if (_titleController.text.isEmpty || _bodyController.text.isEmpty) return;

    setState(() => _isPosting = true);
    await Future.delayed(const Duration(milliseconds: 1500)); // Fake upload
    
    // In a real app, we'd add to the repository.
    // Here we'll just go back to feed.
    if (mounted) {
      setState(() => _isPosting = false);
      context.go('/feed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'CREATE PROMPT',
          style: GoogleFonts.syne(fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 1),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            _buildSectionLabel('THE BASICS'),
            _buildTextField(
              controller: _titleController,
              hintText: 'Prompt Title (e.g. Cinematic Portrait)',
              icon: Icons.title_rounded,
            ),
            const SizedBox(height: 20),
            
            _buildSectionLabel('PROMPT BODY'),
            _buildPromptInput(),
            const SizedBox(height: 4),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _bodyController,
              builder: (context, value, child) {
                return Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${value.text.length} characters',
                    style: GoogleFonts.inter(fontSize: 10, color: Colors.white24, fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            _buildSectionLabel('SELECT AI MODEL'),
            _buildModelSelector(),
            const SizedBox(height: 24),

            _buildSectionLabel('CATEGORY'),
            _buildCategorySelector(),
            const SizedBox(height: 24),

            _buildSectionLabel('TAGS'),
            _buildTagInput(),
            const SizedBox(height: 40),

            Center(
              child: BpSendButton(
                onTap: _postPrompt,
                isLoading: _isPosting,
              ),
            ),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          color: const Color(0xFF7C3AED),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String hintText, required IconData icon}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
          prefixIcon: Icon(icon, color: Colors.white24, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  Widget _buildPromptInput() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _bodyController,
        maxLines: 8,
        style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
        decoration: InputDecoration(
          hintText: 'Paste your amazing prompt here...',
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildModelSelector() {
    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: AiModel.values.length,
        itemBuilder: (context, index) {
          final model = AiModel.values[index];
          final isSelected = _selectedModel == model;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedModel = model);
              HapticFeedback.selectionClick();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: isSelected ? const Color(0xFF7C3AED) : const Color(0xFF1A1A1A),
                border: Border.all(color: isSelected ? Colors.white30 : Colors.white10),
              ),
              child: Center(
                child: Text(
                  model.name.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : Colors.white38,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 10,
      children: Category.values.map((cat) {
        final isSelected = _selectedCategory == cat;
        return GestureDetector(
          onTap: () {
            setState(() => _selectedCategory = cat);
            HapticFeedback.selectionClick();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: isSelected ? const Color(0xFFEC4899) : Colors.transparent,
              border: Border.all(color: isSelected ? Colors.white30 : Colors.white.withOpacity(0.1)),
            ),
            child: Text(
              cat.name.toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.white38,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTagInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_tags.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _tags.map((tag) => Chip(
                label: Text(tag, style: const TextStyle(color: Colors.white, fontSize: 12)),
                backgroundColor: const Color(0xFF2A2A2A),
                deleteIcon: const Icon(Icons.close, size: 14, color: Colors.white38),
                onDeleted: () => setState(() => _tags.remove(tag)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              )).toList(),
            ),
          ),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _tagController,
            onSubmitted: _addTag,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Add tags (e.g. cinematic, realistic)',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
              prefixIcon: const Icon(Icons.local_offer_rounded, color: Colors.white24, size: 18),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 18),
            ),
          ),
        ),
      ],
    );
  }
}
