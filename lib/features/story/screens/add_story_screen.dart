import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/gen/fonts.gen.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../auth/models/user_model.dart';
import '../providers/story_repository.dart';

class AddStoryScreen extends ConsumerStatefulWidget {
  final UserModel currentUser; // User data used when creating the story.
  const AddStoryScreen({super.key, required this.currentUser});

  @override
  ConsumerState<AddStoryScreen> createState() => _AddStoryScreenState();
}

class _AddStoryScreenState extends ConsumerState<AddStoryScreen> {
  final TextEditingController _textController = TextEditingController();
  bool _isLoading = false;

  // Available story background colors.
  final List<Color> _bgColors = [
    const Color(0xFF8B5CF6), // Purple
    const Color(0xFFEF4444), // Red
    const Color(0xFFF59E0B), // Orange
    const Color(0xFF10B981), // Green
    const Color(0xFF3B82F6), // Blue
    const Color(0xFF1F2937), // Dark gray
  ];
  int _currentColorIndex = 0;

  // Available font families.
  final List<String> _fonts = [
    FontFamily.iranSans,
    FontFamily.sahel,
    FontFamily.samim,
    FontFamily.shabnam,
    FontFamily.vazir,
  ];
  int _currentFontIndex = 0;

  void _changeColor() {
    setState(() {
      _currentColorIndex = (_currentColorIndex + 1) % _bgColors.length;
    });
  }

  void _changeFont() {
    setState(() {
      _currentFontIndex = (_currentFontIndex + 1) % _fonts.length;
    });
  }

  void _submitStory() async {
    if (_textController.text.trim().isEmpty) return;
    setState(() => _isLoading = true);

    try {
      await ref.read(storyRepositoryProvider).addStory(
            userName: widget.currentUser.name,
            text: _textController.text.trim(),
            bgColor: _bgColors[_currentColorIndex].toARGB32(),
            fontFamily: _fonts[_currentFontIndex],
          );
      if (mounted) Navigator.pop(context); // Return to the previous screen.
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentColor = _bgColors[_currentColorIndex];
    final currentFont = _fonts[_currentFontIndex];

    return Scaffold(
      backgroundColor: currentColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Top-level controls.
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.x, color: Colors.white, size: 30),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(LucideIcons.type, color: Colors.white, size: 28),
                        onPressed: _changeFont,
                        tooltip: 'تغییر فونت',
                      ),
                      IconButton(
                        icon: const Icon(LucideIcons.palette, color: Colors.white, size: 28),
                        onPressed: _changeColor,
                        tooltip: 'تغییر رنگ',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Story text input.
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: TextField(
                  controller: _textController,
                  autofocus: true,
                  textAlign: TextAlign.center,
                  maxLines: null,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontFamily: currentFont,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'یک متن تایپ کنید',
                    hintStyle: TextStyle(color: Colors.white54, fontSize: 32),
                  ),
                ),
              ),
            ),
            // Floating submit button.
            Positioned(
              bottom: 24,
              right: 24,
              child: FloatingActionButton(
                backgroundColor: Colors.black45,
                elevation: 0,
                onPressed: _isLoading ? null : _submitStory,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Icon(LucideIcons.send, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}