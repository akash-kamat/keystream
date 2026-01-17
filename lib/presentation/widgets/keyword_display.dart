import 'package:flutter/material.dart';

/// Widget for displaying RSVP words with ORP-style highlight
class KeywordDisplay extends StatefulWidget {
  final String currentWord;
  final String? previousWord;
  final String? nextWord;
  final bool isPlaying;
  final Color accentColor;
  final String typography;
  final String layout;
  final double spacingMultiplier;

  const KeywordDisplay({
    super.key,
    required this.currentWord,
    this.previousWord,
    this.nextWord,
    this.isPlaying = false,
    this.accentColor = const Color(0xFF6366F1),
    this.typography = '',
    this.layout = 'horizontal',
    this.spacingMultiplier = 1.0,
  });

  @override
  State<KeywordDisplay> createState() => _KeywordDisplayState();
}

class _KeywordDisplayState extends State<KeywordDisplay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  String _lastWord = '';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );

    _fadeAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _lastWord = widget.currentWord;
    _animationController.forward();
  }

  @override
  void didUpdateWidget(KeywordDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.currentWord != _lastWord) {
      _lastWord = widget.currentWord;
      _animationController.reset();
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  TextStyle get _baseStyle => TextStyle(
    fontSize: 42,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.5 * widget.spacingMultiplier,
    fontFamily: widget.typography.isNotEmpty ? widget.typography : null,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (widget.currentWord.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.play_circle_outline,
            size: 64,
            color: Colors.white.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 20),
          Text(
            'Press play to start',
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ),
        ],
      );
    }

    if (widget.layout == 'vertical') {
      return _buildVerticalLayout();
    }

    return _buildHorizontalLayout();
  }

  Widget _buildHorizontalLayout() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Row(
        children: [
          // Previous word
          Expanded(
            child: widget.previousWord != null
                ? Text(
                    widget.previousWord!,
                    textAlign: TextAlign.right,
                    style: _baseStyle.copyWith(
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                  )
                : const SizedBox(),
          ),

          SizedBox(width: 20 * widget.spacingMultiplier),

          // Current word - ALWAYS CENTERED
          _buildORPWord(widget.currentWord),

          SizedBox(width: 20 * widget.spacingMultiplier),

          // Next word
          Expanded(
            child: widget.nextWord != null
                ? Text(
                    widget.nextWord!,
                    textAlign: TextAlign.left,
                    style: _baseStyle.copyWith(
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalLayout() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Previous word
          if (widget.previousWord != null)
            Text(
              widget.previousWord!,
              style: _baseStyle.copyWith(
                color: Colors.white.withValues(alpha: 0.3),
              ),
            ),

          SizedBox(height: 16 * widget.spacingMultiplier),

          // Current word
          _buildORPWord(widget.currentWord),

          SizedBox(height: 16 * widget.spacingMultiplier),

          // Next word
          if (widget.nextWord != null)
            Text(
              widget.nextWord!,
              style: _baseStyle.copyWith(
                color: Colors.white.withValues(alpha: 0.3),
              ),
            ),
        ],
      ),
    );
  }

  /// Builds the current word with ORP highlighting
  Widget _buildORPWord(String word) {
    if (word.isEmpty) return const SizedBox();

    final orpIndex = _calculateORPIndex(word);

    return RichText(
      text: TextSpan(
        style: _baseStyle,
        children: [
          if (orpIndex > 0)
            TextSpan(
              text: word.substring(0, orpIndex),
              style: const TextStyle(color: Colors.white),
            ),
          TextSpan(
            text: word[orpIndex],
            style: TextStyle(color: widget.accentColor),
          ),
          if (orpIndex < word.length - 1)
            TextSpan(
              text: word.substring(orpIndex + 1),
              style: const TextStyle(color: Colors.white),
            ),
        ],
      ),
    );
  }

  int _calculateORPIndex(String word) {
    final length = word.length;
    if (length <= 1) return 0;
    if (length <= 3) return 0;
    if (length <= 5) return 1;
    if (length <= 9) return 2;
    if (length <= 13) return 3;
    return (length * 0.25).floor();
  }
}
