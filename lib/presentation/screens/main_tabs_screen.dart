import 'package:flutter/material.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:provider/provider.dart';
import 'home_screen.dart';
import 'folders_screen.dart';
import 'bookmarks_screen.dart';
import 'settings_screen.dart';
import 'new_session_screen.dart';
import '../providers/home_actions_provider.dart';
import '../../core/utils/haptics_service.dart';

class MainTabsScreen extends StatefulWidget {
  const MainTabsScreen({super.key});

  @override
  State<MainTabsScreen> createState() => _MainTabsScreenState();
}

class _MainTabsScreenState extends State<MainTabsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _lastIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_handleTabChange);
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final barColor = isDark
      ? theme.colorScheme.surfaceContainerHighest
      : theme.colorScheme.surface;
    final shadowColor = isDark
      ? const Color.fromARGB(255, 76, 76, 76).withValues(alpha: 0.6)
        : Colors.black.withValues(alpha: 0.12);

    return BottomBar(
      barDecoration: BoxDecoration(
        color: barColor,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: isDark ? 18 : 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      icon: (width, height) => const SizedBox.shrink(),
      width: MediaQuery.of(context).size.width * 0.9,
      borderRadius: BorderRadius.circular(30),
      offset: 12,
      hideOnScroll: false,
      showIcon: false,
      child: _buildTabBar(theme),
      body: (context, controller) => TabBarView(
        controller: _tabController,
        physics: const BouncingScrollPhysics(),
        children: const [
          HomeScreen(),
          FoldersScreen(),
          BookmarksScreen(),
          SettingsScreen(),
        ],
      ),
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    return SizedBox(
      height: 64,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _NavIcon(
            icon: Icons.home_filled,
            index: 0,
            controller: _tabController,
          ),
          _NavIcon(
            icon: Icons.folder_outlined,
            index: 1,
            controller: _tabController,
          ),
          _AddButton(onTap: () => _openPlusSheet(context)),
          _NavIcon(
            icon: Icons.bookmark_outline,
            index: 2,
            controller: _tabController,
          ),
          _NavIcon(
            icon: Icons.settings_outlined,
            index: 3,
            controller: _tabController,
          ),
        ],
      ),
    );
  }

  void _handleTabChange() {
    if (_tabController.index != _lastIndex) {
      _lastIndex = _tabController.index;
      HapticsService.nav();
    }
  }

  void _openNewSession(BuildContext context) {
    context.read<HomeActionsProvider>().openNewSession();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NewSessionScreen()),
    );
  }

  void _openUpload(BuildContext context) {
    context.read<HomeActionsProvider>().openUpload();
  }

  void _openUrl(BuildContext context) {
    context.read<HomeActionsProvider>().openUrl();
  }

  void _openPlusSheet(BuildContext context) {
    HapticsService.tap();
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SheetAction(
              icon: Icons.upload_file_rounded,
              label: 'Upload Document',
              onTap: () {
                Navigator.pop(context);
                _openUpload(context);
              },
            ),
            _SheetAction(
              icon: Icons.link_rounded,
              label: 'Import URL',
              onTap: () {
                Navigator.pop(context);
                _openUrl(context);
              },
            ),
            _SheetAction(
              icon: Icons.edit_note_rounded,
              label: 'Paste Text',
              onTap: () {
                Navigator.pop(context);
                _openNewSession(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final int index;
  final TabController controller;

  const _NavIcon({
    required this.icon,
    required this.index,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final selected = controller.index == index;
        return IconButton(
          onPressed: () {
            HapticsService.nav();
            controller.animateTo(index);
          },
          icon: Icon(
            icon,
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
          ),
        );
      },
    );
  }
}

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {
        HapticsService.nav();
        onTap();
      },
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: theme.colorScheme.primary,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.add,
          color: theme.colorScheme.onPrimary,
        ),
      ),
    );
  }
}

class _SheetAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: onTap,
    );
  }
}
