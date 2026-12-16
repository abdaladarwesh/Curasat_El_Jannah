import 'package:flutter/material.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/checklist_provider.dart';
import '../theme/app_theme.dart';
import '../providers/ui_state_provider.dart';
import 'dashboard_screen.dart';
import 'checklist_screen.dart';
import 'analytics_screen.dart';
import 'profile_screen.dart';
import 'quran_downloader_screen.dart';
import 'mushaf_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      Provider.of<ChecklistProvider>(
        context,
        listen: false,
      ).checkAndResetIfNewDay();
    }
  }

  static const List<Widget> _screens = [
    DashboardScreen(),
    ChecklistScreen(),
    AnalyticsScreen(),
    QuranDownloaderScreen(),
    MushafScreen(),
    ProfileScreen(),
  ];

  /// Tabs are built the first time they are opened. Without this the
  /// IndexedStack builds all six screens (and every GlassCard in them) on the
  /// first frame, which is most of the startup cost on a slow phone.
  final Set<int> _openedTabs = {0};

  final List<_NavItem> _navItems = const [
    _NavItem(
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard,
      label: 'الرئيسية',
    ),
    _NavItem(
      icon: Icons.checklist_outlined,
      activeIcon: Icons.checklist,
      label: 'المهام',
    ),
    _NavItem(
      icon: Icons.analytics_outlined,
      activeIcon: Icons.analytics,
      label: 'إلتزامك',
    ),
    _NavItem(
      icon: Icons.download_outlined,
      activeIcon: Icons.download,
      label: 'الصوتيات',
    ),
    _NavItem(
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book,
      label: 'المصحف',
    ),
    _NavItem(
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      label: 'الإعدادات',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Only the selected tab is needed here, so a prayer toggle or a slider
    // drag no longer rebuilds the whole shell.
    final currentIndex = context.select<ChecklistProvider, int>(
      (provider) => provider.currentTabIndex,
    );
    final uiState = context.watch<UiStateProvider>();
    _openedTabs.add(currentIndex);

    // Determine if the app bar should be shown
    final showAppBar = currentIndex != 4;

    return Scaffold(
      appBar: showAppBar
          ? AppBar(
              title: Text(
                'كراسة الجنة',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              centerTitle: true,
            )
          : null,
      body: BottomBar(
        layout: BottomBarLayout(
          width: MediaQuery.of(context).size.width,
          offset: 16,
          borderRadius: BorderRadius.circular(28),
          alignment: Alignment.bottomCenter,
          fit: StackFit.expand,
          clip: Clip.none,
        ),
        theme: const BottomBarThemeData(
          barDecoration: BoxDecoration(color: Colors.transparent),
          iconWidth: 30,
          iconHeight: 30,
        ),
        scrollBehavior: const BottomBarScrollBehavior(hideOnScroll: true),
        showIcon: false,
        body: IndexedStack(
          index: currentIndex,
          children: List<Widget>.generate(
            _screens.length,
            (index) => _openedTabs.contains(index)
                ? _screens[index]
                : const SizedBox.shrink(),
          ),
        ),
        child: AnimatedSlide(
          offset: uiState.showOverlays ? Offset.zero : const Offset(0, 1.5),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: AnimatedOpacity(
            opacity: uiState.showOverlays ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.black.withValues(alpha: 0.8)
                    : Colors.white.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.white.withValues(alpha: 0.4),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.black.withValues(alpha: 0.2)
                        : const Color(0xFF003527).withValues(alpha: 0.08),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: IgnorePointer(
                ignoring: !uiState.showOverlays,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(_navItems.length, (index) {
                    final isActive = currentIndex == index;
                    return GestureDetector(
                      onTap: () {
                        final provider = context.read<ChecklistProvider>();
                        if (index == 0 && currentIndex != index) {
                          provider.nextQuote();
                        }
                        provider.setScrollToSection("prayers");
                        provider.setTabIndex(index);
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 8,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isActive
                                  ? _navItems[index].activeIcon
                                  : _navItems[index].icon,
                              size: 24,
                              color: isActive
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer
                                  : Theme.of(context).colorScheme.outline,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _navItems[index].label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isActive
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: isActive
                                    ? Theme.of(
                                        context,
                                      ).colorScheme.primaryContainer
                                    : Theme.of(context).colorScheme.outline,
                              ),
                            ),
                            if (isActive)
                              Container(
                                margin: EdgeInsets.only(top: 4),
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primaryContainer,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    ));
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
/*

hello everyone iam abdullah mohammed
u dum ass
idunno that feels very wrong about this idont know 

i am feeling 


 */
