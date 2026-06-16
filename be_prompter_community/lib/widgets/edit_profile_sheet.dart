import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../data/local_auth_db.dart';

void showEditProfileSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const EditProfileSheet(),
  );
}

class EditProfileSheet extends ConsumerStatefulWidget {
  const EditProfileSheet({super.key});

  @override
  ConsumerState<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<EditProfileSheet> {
  late TextEditingController _displayNameController;
  late TextEditingController _bioController;
  String? _selectedColor;

  final List<String> _avatarColors = [
    'FF7C3AED', // Purple
    'FFD946EF', // Pink
    'FF3B82F6', // Blue
    'FF10B981', // Green
    'FFF59E0B', // Amber
    'FFEF4444', // Red
    'FF14B8A6', // Teal
    'FF6366F1', // Indigo
  ];

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _displayNameController = TextEditingController(text: user?.displayName ?? '');
    _bioController = TextEditingController(text: user?.bio ?? '');
    _selectedColor = user?.avatarColor ?? _avatarColors[0];
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    await LocalAuthDb.updateProfile(
      userId: user.id,
      displayName: _displayNameController.text.trim(),
      bio: _bioController.text.trim(),
      avatarColor: _selectedColor,
    );

    ref.read(currentUserProvider.notifier).refresh();
    
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Profile updated successfully!'),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeDataProvider);
    
    return Container(
      padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 40),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: theme.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(width: 40, height: 4, decoration: BoxDecoration(color: theme.border, borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 24),
          Text('EDIT PROFILE', style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.w900, color: theme.textPrimary, letterSpacing: 1.5)),
          const SizedBox(height: 24),
          
          _buildTextField(theme, 'Display Name', _displayNameController, Icons.badge_outlined),
          const SizedBox(height: 20),
          _buildTextField(theme, 'Bio', _bioController, Icons.info_outline, maxLines: 3),
          const SizedBox(height: 24),
          
          Text('AVATAR COLOR', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: theme.textSecondary, letterSpacing: 1)),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _avatarColors.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final colorHex = _avatarColors[index];
                final color = Color(int.parse(colorHex, radix: 16));
                final isSelected = _selectedColor == colorHex;
                
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = colorHex),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(color: isSelected ? Colors.white : Colors.transparent, width: 3),
                      boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 10)] : [],
                    ),
                    child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 32),
          
          ElevatedButton(
            onPressed: _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.accent,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 8,
              shadowColor: theme.accent.withOpacity(0.4),
            ),
            child: Text('SAVE CHANGES', style: GoogleFonts.syne(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1)),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(AppThemeData theme, String label, TextEditingController controller, IconData icon, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: theme.textSecondary, letterSpacing: 1)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: TextStyle(color: theme.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            filled: true,
            fillColor: theme.background,
            prefixIcon: Icon(icon, color: theme.accent, size: 18),
            contentPadding: const EdgeInsets.all(16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: theme.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: theme.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: theme.accent)),
          ),
        ),
      ],
    );
  }
}
