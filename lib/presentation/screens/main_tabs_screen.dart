import 'package:flutter/material.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'home_screen.dart';
import 'folders_screen.dart';
import 'bookmarks_screen.dart';
import 'settings_screen.dart';
import 'new_session_screen.dart';

class MainTabsScreen extends StatefulWidget {
  const MainTabsScreen({super.key});

  @override
  State<MainTabsScreen> createState() => _MainTabsScreenState();
}

class _MainTabsScreenState extends State<MainTabsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BottomBar(
      barDecoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      icon: (width, height) => const SizedBox.shrink(),
      width: MediaQuery.of(context).size.width * 0.9,
      borderRadius: BorderRadius.circular(30),
      offset: 12,
      hideOnScroll: true,
      showIcon: false,
      child: _buildTabBar(theme),
      body: (context, controller) => TabBarView(
        controller: _tabController,
        physics: const BouncingScrollPhysics(),
        children: const [
          HomeScreen(),
          FoldersScreen(),
          SizedBox.shrink(),
          BookmarksScreen(),
          SettingsScreen(),
        ],
      ),
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    return SizedBox(
      height: 64,
      child: TabBar(
        controller: _tabController,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: Colors.transparent),
        ),
        labelColor: theme.colorScheme.primary,
        unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
        onTap: (index) {
          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NewSessionScreen()),
            );
            return;
          }
        },
        tabs: [
          const Tab(icon: Icon(Icons.home_filled)),
          const Tab(icon: Icon(Icons.folder_outlined)),
          Tab(
            icon: Container(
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
          ),
          const Tab(icon: Icon(Icons.bookmark_outline)),
          const Tab(icon: Icon(Icons.settings_outlined)),
        ],
      ),
    );
  }
}
