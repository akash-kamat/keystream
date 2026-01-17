import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/session_provider.dart';
import '../widgets/keyword_display.dart';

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
  }

  @override
  void dispose() {
    _playerProvider?.pause();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Consumer<PlayerProvider>(
      builder: (context, player, child) {
        final session = player.currentSession;

        if (session == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('No session loaded')),
          );
        }

        return Theme(
          data: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: settings.readerBackground,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
          ),
          child: Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white70),
                onPressed: () {
                  player.pause();
                  Navigator.pop(context);
                },
              ),
              title: _isEditingTitle
                  ? _buildEditableTitle(session.id)
                  : GestureDetector(
                      onTap: () {
                        _titleController.text = session.title;
                        setState(() => _isEditingTitle = true);
                      },
                      child: Text(
                        session.title,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.replay, color: Colors.white70),
                  tooltip: 'Restart',
                  onPressed: player.restart,
                ),
                IconButton(
                  icon: const Icon(Icons.tune, color: Colors.white70),
                  tooltip: 'Settings',
                  onPressed: () =>
                      _showSettingsSheet(context, player, settings),
                ),
              ],
            ),
            body: SafeArea(
              child: Column(
                children: [
                  // Main word display
                  Expanded(
                    child: GestureDetector(
                      onTap: player.togglePlayPause,
                      child: Container(
                        color: Colors.transparent,
                        child: Stack(
                          children: [
                            // Crosshair background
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
                            // Word display
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: KeywordDisplay(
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
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Controls
                  _buildControls(player, settings),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEditableTitle(String sessionId) {
    return TextField(
      controller: _titleController,
      autofocus: true,
      style: const TextStyle(color: Colors.white, fontSize: 16),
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
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
              Text(
                '${player.wpm} WPM',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Timeline Scrubber (main slider)
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: settings.accentColor,
              inactiveTrackColor: Colors.white.withValues(alpha: 0.15),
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
                player.pause();
                player.jumpTo(value.round());
              },
              onChangeEnd: (value) {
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
                onPressed: () => player.skipBackward(10),
                icon: const Icon(Icons.replay_10),
                iconSize: 32,
                color: Colors.white.withValues(alpha: 0.7),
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
                  onPressed: player.togglePlayPause,
                  icon: Icon(player.isPlaying ? Icons.pause : Icons.play_arrow),
                  iconSize: 36,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 24),

              IconButton(
                onPressed: () => player.skipForward(10),
                icon: const Icon(Icons.forward_10),
                iconSize: 32,
                color: Colors.white.withValues(alpha: 0.7),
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
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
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
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                const Text(
                  'Reader Settings',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),

                // WPM Slider
                _buildSettingLabel('Speed'),
                _WpmSlider(
                  initialWpm: player.wpm,
                  accentColor: settings.accentColor,
                  onChanged: (value) => player.setWpm(value),
                ),
                const SizedBox(height: 16),

                // Layout
                _buildSettingLabel('Layout'),
                Row(
                  children: [
                    _buildOptionChip(
                      'Horizontal',
                      settings.layout == 'horizontal',
                      () => settings.setLayout('horizontal'),
                      settings.accentColor,
                    ),
                    const SizedBox(width: 8),
                    _buildOptionChip(
                      'Vertical',
                      settings.layout == 'vertical',
                      () => settings.setLayout('vertical'),
                      settings.accentColor,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Crosshair
                _buildSettingLabel('Crosshair'),
                Row(
                  children: [
                    _buildOptionChip(
                      'Off',
                      !settings.crosshairEnabled,
                      () => settings.setCrosshairEnabled(false),
                      settings.accentColor,
                    ),
                    const SizedBox(width: 8),
                    _buildOptionChip(
                      'On',
                      settings.crosshairEnabled,
                      () => settings.setCrosshairEnabled(true),
                      settings.accentColor,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Spacing
                _buildSettingLabel('Spacing'),
                Row(
                  children: [
                    _buildOptionChip(
                      'Compact',
                      settings.spacing == 'compact',
                      () => settings.setSpacing('compact'),
                      settings.accentColor,
                    ),
                    const SizedBox(width: 8),
                    _buildOptionChip(
                      'Normal',
                      settings.spacing == 'normal',
                      () => settings.setSpacing('normal'),
                      settings.accentColor,
                    ),
                    const SizedBox(width: 8),
                    _buildOptionChip(
                      'Relaxed',
                      settings.spacing == 'relaxed',
                      () => settings.setSpacing('relaxed'),
                      settings.accentColor,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Background
                _buildSettingLabel('Background'),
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
                                : Colors.white24,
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
                _buildSettingLabel('Typography'),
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

  Widget _buildSettingLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 12,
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
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? accentColor : Colors.white24,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? accentColor : Colors.white70,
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

  const _WpmSlider({
    required this.initialWpm,
    required this.accentColor,
    required this.onChanged,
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
            inactiveColor: Colors.white24,
            onChanged: (value) {
              setState(() => _wpm = value);
            },
            onChangeEnd: (value) {
              widget.onChanged(value.round());
            },
          ),
        ),
        SizedBox(
          width: 80,
          child: Text(
            '${_wpm.round()} WPM',
            style: const TextStyle(color: Colors.white70),
          ),
        ),
      ],
    );
  }
}
