import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/session_provider.dart';
import '../providers/session_extras_provider.dart';
import '../widgets/keyword_display.dart';
import '../../core/utils/haptics_service.dart';

/// Main RSVP player screen
class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  bool _isEditingTitle = false;
  late TextEditingController _titleController;
  PlayerProvider? _playerProvider;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _playerProvider ??= context.read<PlayerProvider>();
    final sessionId = _playerProvider?.currentSession?.id;
    if (sessionId != null) {
      context.read<SessionExtrasProvider>().loadForSession(sessionId);
    }
  }

  @override
  void dispose() {
    _playerProvider?.pause(notify: false);
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 1. Watch settings - this only rebuilds when settings change, not on player ticks
    final settings = context.watch<SettingsProvider>();
    final playerProvider = context.read<PlayerProvider>();
    final extras = context.watch<SessionExtrasProvider>();

    // 2. Pre-calculate Theme (only depends on settings)
    final globalTheme = Theme.of(context);
    final isReaderDark = settings.readerBackground.computeLuminance() < 0.5;
    final readerTheme = globalTheme.copyWith(
      scaffoldBackgroundColor: settings.readerBackground,
      brightness: isReaderDark ? Brightness.dark : Brightness.light,
      appBarTheme: globalTheme.appBarTheme.copyWith(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(
          color: isReaderDark ? Colors.white70 : Colors.black87,
        ),
        titleTextStyle: TextStyle(
          color: isReaderDark ? Colors.white70 : Colors.black87,
          fontSize: 16,
        ),
      ),
      textTheme: globalTheme.textTheme.apply(
        bodyColor: isReaderDark ? Colors.white70 : Colors.black87,
        displayColor: isReaderDark ? Colors.white : Colors.black,
      ),
      iconTheme: IconThemeData(
        color: isReaderDark ? Colors.white70 : Colors.black87,
      ),
    );

    // 3. Initial null check for session (using select to avoid unnecessary rebuilds)
    // We only need to know if session is null initially or if it becomes null
    final hasSession = context.select<PlayerProvider, bool>(
      (p) => p.currentSession != null,
    );

    if (!hasSession) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('No session loaded')),
      );
    }

    return Theme(
      data: readerTheme,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              HapticsService.tap();
              playerProvider.pause();
              Navigator.pop(context);
            },
          ),
          // Only rebuild title if it changes
          title: Selector<PlayerProvider, String>(
            selector: (_, p) => p.currentSession?.title ?? '',
            builder: (context, title, _) {
              return _isEditingTitle
                  ? _buildEditableTitle(playerProvider.currentSession!.id)
                  : GestureDetector(
                      onTap: () {
                        _titleController.text = title;
                        setState(() => _isEditingTitle = true);
                      },
                      child: Text(
                        title,
                        overflow: TextOverflow.ellipsis,
                        style: readerTheme.textTheme.titleMedium,
                      ),
                    );
            },
          ),
          actions: [
            IconButton(
              icon: Icon(
                _isBookmarked(extras, playerProvider.currentIndex)
                    ? Icons.bookmark
                    : Icons.bookmark_add_outlined,
              ),
              tooltip: 'Add bookmark',
              onPressed: () => _addBookmark(context, playerProvider),
            ),
            IconButton(
              icon: Icon(
                _isHighlighted(extras, playerProvider.currentIndex)
                    ? Icons.highlight_alt
                    : Icons.highlight_alt_outlined,
              ),
              tooltip: 'Highlight word',
              onPressed: () => _addHighlight(context, playerProvider, settings),
            ),
            IconButton(
              icon: const Icon(Icons.replay),
              tooltip: 'Restart',
              onPressed: () {
                HapticsService.tap();
                playerProvider.restart();
              },
            ),
            IconButton(
              icon: const Icon(Icons.tune),
              tooltip: 'Settings',
              onPressed: () {
                HapticsService.tap();
                _showSettingsSheet(
                  context,
                  playerProvider,
                  settings,
                  globalTheme,
                );
              },
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Main word display - consumes PlayerProvider for word updates
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticsService.tap(
                      strength: playerProvider.readerHapticsStrength,
                    );
                    playerProvider.togglePlayPause();
                  },
                  child: Container(
                    // Transparent container for hit testing
                    color: Colors.transparent,
                    child: Stack(
                      children: [
                        // Crosshair depends only on settings, so it's static relative to player ticks
                        if (settings.crosshairEnabled)
                          Center(
                            child: Container(
                              width: double.infinity,
                              height: 60,
                              decoration: BoxDecoration(
                                border: Border(
                                  top: BorderSide(
                                    color: settings.accentColor.withValues(
                                      alpha: 0.3,
                                    ),
                                    width: 1,
                                  ),
                                  bottom: BorderSide(
                                    color: settings.accentColor.withValues(
                                      alpha: 0.3,
                                    ),
                                    width: 1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        // Word display - needs frequent updates
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Consumer<PlayerProvider>(
                              builder: (context, player, _) => KeywordDisplay(
                                currentWord: player.currentWord,
                                previousWord: player.previousWord,
                                nextWord: player.nextWord,
                                isPlaying: player.isPlaying,
                                accentColor: settings.accentColor,
                                typography: settings.typography,
                                layout: settings.layout,
                                spacingMultiplier: settings.spacingMultiplier,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Controls - needs frequent updates for slider/progress
              Consumer<PlayerProvider>(
                builder: (context, player, _) =>
                    _buildControls(player, settings),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addBookmark(
    BuildContext context,
    PlayerProvider player,
  ) async {
    final sessionId = player.currentSession?.id;
    if (sessionId == null) return;

    final extras = context.read<SessionExtrasProvider>();
    final existing = extras.bookmarks
        .where((b) => b.wordIndex == player.currentIndex)
        .toList();
    if (existing.isNotEmpty) {
      await extras.deleteBookmark(existing.first.id);
      if (context.mounted) {
        HapticsService.selection(
          strength: player.readerHapticsStrength,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bookmark removed')),
        );
      }
      return;
    }

    final word = player.currentWord;
    await context.read<SessionExtrasProvider>().addBookmark(
          sessionId: sessionId,
          wordIndex: player.currentIndex,
          label: word.isEmpty ? null : word,
        );

    if (context.mounted) {
      HapticsService.selection(
        strength: player.readerHapticsStrength,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bookmark added')),
      );
    }
  }

  Future<void> _addHighlight(
    BuildContext context,
    PlayerProvider player,
    SettingsProvider settings,
  ) async {
    final sessionId = player.currentSession?.id;
    if (sessionId == null) return;

    final extras = context.read<SessionExtrasProvider>();
    final existing = extras.highlights
        .where((h) =>
            h.startIndex <= player.currentIndex &&
            h.endIndex >= player.currentIndex)
        .toList();
    if (existing.isNotEmpty) {
      await extras.deleteHighlight(existing.first.id);
      if (context.mounted) {
        HapticsService.selection(
          strength: player.readerHapticsStrength,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Highlight removed')),
        );
      }
      return;
    }

    await context.read<SessionExtrasProvider>().addHighlight(
          sessionId: sessionId,
          startIndex: player.currentIndex,
          endIndex: player.currentIndex,
          color: settings.accentColor.value,
        );

    if (context.mounted) {
      HapticsService.selection(
        strength: player.readerHapticsStrength,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Highlight added')),
      );
    }
  }

  bool _isBookmarked(SessionExtrasProvider extras, int index) {
    return extras.bookmarks.any((b) => b.wordIndex == index);
  }

  bool _isHighlighted(SessionExtrasProvider extras, int index) {
    return extras.highlights.any(
      (h) => h.startIndex <= index && h.endIndex >= index,
    );
  }

  Widget _buildEditableTitle(String sessionId) {
    return TextField(
      controller: _titleController,
      autofocus: true,
      style: Theme.of(context).textTheme.titleMedium,
      decoration: const InputDecoration(
        border: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.zero,
      ),
      onSubmitted: (value) => _saveTitle(sessionId, value),
      onEditingComplete: () => _saveTitle(sessionId, _titleController.text),
    );
  }

  void _saveTitle(String sessionId, String newTitle) {
    if (newTitle.trim().isNotEmpty) {
      final trimmedTitle = newTitle.trim();
      // Update in storage
      context.read<SessionProvider>().updateSessionTitle(
        sessionId,
        trimmedTitle,
      );
      // Update in player for immediate UI update
      context.read<PlayerProvider>().updateTitle(trimmedTitle);
    }
    setState(() => _isEditingTitle = false);
  }

  Widget _buildControls(PlayerProvider player, SettingsProvider settings) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          // Progress info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${player.currentIndex + 1} / ${player.totalWords}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(
                    context,
                  ).textTheme.bodySmall?.color?.withValues(alpha: 0.5),
                ),
              ),
              Text(
                '${player.wpm} WPM',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(
                    context,
                  ).textTheme.bodySmall?.color?.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Timeline Scrubber (main slider)
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: settings.accentColor,
              inactiveTrackColor: Theme.of(
                context,
              ).primaryColor.withValues(alpha: 0.15),
              thumbColor: settings.accentColor,
              overlayColor: settings.accentColor.withValues(alpha: 0.2),
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            ),
            child: Slider(
              value: player.totalWords > 1 ? player.currentIndex.toDouble() : 0,
              min: 0,
              max: (player.totalWords - 1).clamp(1, double.infinity).toDouble(),
              onChanged: (value) {
                HapticsService.scrubTick(
                  strength: player.readerHapticsStrength,
                );
                player.pause();
                player.jumpTo(value.round());
              },
              onChangeEnd: (value) {
                HapticsService.selection(
                  strength: player.readerHapticsStrength,
                );
                player.jumpTo(value.round());
              },
            ),
          ),
          const SizedBox(height: 12),

          // Playback buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () {
                  HapticsService.tap(
                    strength: player.readerHapticsStrength,
                  );
                  player.skipBackward(10);
                },
                icon: const Icon(Icons.replay_10),
                iconSize: 32,
                // Color handled by Theme
              ),
              const SizedBox(width: 24),

              // Play/Pause
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: settings.accentColor,
                ),
                child: IconButton(
                  onPressed: () {
                    HapticsService.tap(
                      strength: player.readerHapticsStrength,
                    );
                    player.togglePlayPause();
                  },
                  icon: Icon(player.isPlaying ? Icons.pause : Icons.play_arrow),
                  iconSize: 36,
                  color:
                      Colors.white, // Keep white for contrast on accent color
                ),
              ),
              const SizedBox(width: 24),

              IconButton(
                onPressed: () {
                  HapticsService.tap(
                    strength: player.readerHapticsStrength,
                  );
                  player.skipForward(10);
                },
                icon: const Icon(Icons.forward_10),
                iconSize: 32,
                // Color handled by Theme
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSettingsSheet(
    BuildContext context,
    PlayerProvider player,
    SettingsProvider settings,
    ThemeData theme,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.85,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.dividerColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  'Reader Settings',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),

                // WPM Slider
                _buildSettingLabel('Speed', theme),
                _WpmSlider(
                  initialWpm: player.wpm,
                  accentColor: settings.accentColor,
                  onChanged: (value) => player.setWpm(value),
                  textColor: theme.textTheme.bodyMedium?.color ?? Colors.white,
                  hapticsStrength: player.readerHapticsStrength,
                ),
                const SizedBox(height: 16),

                // Layout
                _buildSettingLabel('Layout', theme),
                Row(
                  children: [
                    _buildOptionChip(
                      'Horizontal',
                      settings.layout == 'horizontal',
                      () => settings.setLayout('horizontal'),
                      settings.accentColor,
                      theme,
                    ),
                    const SizedBox(width: 8),
                    _buildOptionChip(
                      'Vertical',
                      settings.layout == 'vertical',
                      () => settings.setLayout('vertical'),
                      settings.accentColor,
                      theme,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Crosshair
                _buildSettingLabel('Crosshair', theme),
                Row(
                  children: [
                    _buildOptionChip(
                      'Off',
                      !settings.crosshairEnabled,
                      () => settings.setCrosshairEnabled(false),
                      settings.accentColor,
                      theme,
                    ),
                    const SizedBox(width: 8),
                    _buildOptionChip(
                      'On',
                      settings.crosshairEnabled,
                      () => settings.setCrosshairEnabled(true),
                      settings.accentColor,
                      theme,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Spacing
                _buildSettingLabel('Spacing', theme),
                Row(
                  children: [
                    _buildOptionChip(
                      'Compact',
                      settings.spacing == 'compact',
                      () => settings.setSpacing('compact'),
                      settings.accentColor,
                      theme,
                    ),
                    const SizedBox(width: 8),
                    _buildOptionChip(
                      'Normal',
                      settings.spacing == 'normal',
                      () => settings.setSpacing('normal'),
                      settings.accentColor,
                      theme,
                    ),
                    const SizedBox(width: 8),
                    _buildOptionChip(
                      'Relaxed',
                      settings.spacing == 'relaxed',
                      () => settings.setSpacing('relaxed'),
                      settings.accentColor,
                      theme,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Background
                _buildSettingLabel('Background', theme),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: readerBackgrounds.map((bg) {
                    final isSelected =
                        settings.readerBackground.toARGB32() ==
                        bg.color.toARGB32();
                    return GestureDetector(
                      onTap: () => settings.setReaderBackground(bg.color),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: bg.color,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? settings.accentColor
                                : theme.dividerColor,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                color: settings.accentColor,
                                size: 20,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Typography
                _buildSettingLabel('Typography', theme),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: typographyPresets.map((preset) {
                    final isSelected = settings.typography == preset.fontFamily;
                    return _buildOptionChip(
                      preset.name,
                      isSelected,
                      () => settings.setTypography(preset.fontFamily),
                      settings.accentColor,
                      theme,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32),

                // Haptics (per session)
                _buildSettingLabel('Reader haptics', theme),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: HapticsStrength.values.map((strength) {
                    final isSelected =
                        player.readerHapticsStrength == strength;
                    return _buildOptionChip(
                      _hapticsLabel(strength),
                      isSelected,
                      () => _setSessionHaptics(context, player, strength),
                      settings.accentColor,
                      theme,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _hapticsLabel(HapticsStrength strength) {
    switch (strength) {
      case HapticsStrength.off:
        return 'Off';
      case HapticsStrength.subtle:
        return 'Subtle';
      case HapticsStrength.normal:
        return 'Normal';
      case HapticsStrength.strong:
        return 'Strong';
    }
  }

  Future<void> _setSessionHaptics(
    BuildContext context,
    PlayerProvider player,
    HapticsStrength strength,
  ) async {
    final sessionId = player.currentSession?.id;
    if (sessionId == null) return;
    player.setReaderHapticsStrength(strength);
    await context.read<SessionProvider>().updateSessionHaptics(
          sessionId,
          strength,
        );
  }

  Widget _buildSettingLabel(String label, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildOptionChip(
    String label,
    bool isSelected,
    VoidCallback onTap,
    Color accentColor,
    ThemeData theme,
  ) {
    return GestureDetector(
      onTap: () {
        HapticsService.selection();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withValues(alpha: 0.2)
              : theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.5,
                ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? accentColor : Colors.transparent,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? accentColor
                : theme.colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

/// Separate widget for WPM slider to prevent lag
class _WpmSlider extends StatefulWidget {
  final int initialWpm;
  final Color accentColor;
  final ValueChanged<int> onChanged;
  final Color textColor;
  final HapticsStrength hapticsStrength;

  const _WpmSlider({
    required this.initialWpm,
    required this.accentColor,
    required this.onChanged,
    required this.textColor,
    required this.hapticsStrength,
  });

  @override
  State<_WpmSlider> createState() => _WpmSliderState();
}

class _WpmSliderState extends State<_WpmSlider> {
  late double _wpm;

  @override
  void initState() {
    super.initState();
    _wpm = widget.initialWpm.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Slider(
            value: _wpm,
            min: 60,
            max: 800,
            divisions: 74,
            activeColor: widget.accentColor,
            inactiveColor: widget.textColor.withValues(alpha: 0.2),
            onChanged: (value) {
              HapticsService.scrubTick(strength: widget.hapticsStrength);
              setState(() => _wpm = value);
            },
            onChangeEnd: (value) {
              HapticsService.selection(strength: widget.hapticsStrength);
              widget.onChanged(value.round());
            },
          ),
        ),
        SizedBox(
          width: 80,
          child: Text(
            '${_wpm.round()} WPM',
            style: TextStyle(color: widget.textColor),
          ),
        ),
      ],
    );
  }
}
