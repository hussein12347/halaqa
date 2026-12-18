import 'package:flutter/material.dart';
import 'package:sidebarx/sidebarx.dart';

import '../../../../core/helpers/adaptive_layout.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/assets.dart';
import '../../../../generated/l10n.dart';
import '../../../meeting/presentation/views/home_meeting_view.dart';
import '../../../quran/presentation/views/quran_view.dart';
import '../../../settings/presentation/views/settings_view.dart';
import '../widgets/desktop_sidebar.dart';
import '../widgets/mobile_nav_bar.dart';
import '../widgets/nav_destination.dart';

class NavBar extends StatefulWidget {
  const NavBar({super.key});

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  int _selectedIndex = 0;
  bool? _lastDefaultExtended;
  late final SidebarXController _sidebarController;

  @override
  void initState() {
    super.initState();
    _sidebarController = SidebarXController(
      selectedIndex: _selectedIndex,
      extended: true,
    );
    _sidebarController.addListener(_onSidebarChanged);
  }

  void _onSidebarChanged() {
    if (_sidebarController.selectedIndex != _selectedIndex) {
      setState(() {
        _selectedIndex = _sidebarController.selectedIndex;
      });
    }
  }

  void _selectIndex(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    if (_sidebarController.selectedIndex != index) {
      _sidebarController.selectIndex(index);
    }
  }

  List<NavDestination> _destinations(BuildContext context) {
    final s = S.of(context);
    return [
      NavDestination(
        label: s.navMain,
        svgPath: AppAssets.mainSvg,
        fallbackIcon: Icons.home_outlined,
      ),
      NavDestination(
        label: s.navQuran,
        svgPath: AppAssets.quranSvg,
        fallbackIcon: Icons.menu_book_outlined,
      ),
      NavDestination(
        label: s.navSetting,
        svgPath: AppAssets.settingSvg,
        fallbackIcon: Icons.settings_outlined,
      ),
    ];
  }

  @override
  void dispose() {
    _sidebarController.removeListener(_onSidebarChanged);
    _sidebarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destinations = _destinations(context);
    final body = IndexedStack(
      index: _selectedIndex,
      children: [
        for (var i = 0; i < destinations.length; i++)
          _buildPage(context, destinations, i),
      ],
    );

    return AdaptiveLayout(
      mobileLayout: (context) => AppGlassBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          body: SafeArea(bottom: false, child: body),
          bottomNavigationBar: MobileNavBar(
            destinations: destinations,
            selectedIndex: _selectedIndex,
            onTabChange: _selectIndex,
          ),
        ),
      ),
      tabletLayout: (context) => _buildDesktopScaffold(
        destinations,
        body,
        defaultExtended: false,
      ),
      desktopLayout: (context) => _buildDesktopScaffold(
        destinations,
        body,
        defaultExtended: true,
      ),
    );
  }

  Widget _buildDesktopScaffold(
    List<NavDestination> destinations,
    Widget body, {
    required bool defaultExtended,
  }) {
    if (_lastDefaultExtended != defaultExtended) {
      _lastDefaultExtended = defaultExtended;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _sidebarController.extended != defaultExtended) {
          _sidebarController.setExtended(defaultExtended);
        }
      });
    }

    return AppGlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Row(
          children: [
            DesktopSidebar(
              controller: _sidebarController,
              destinations: destinations,
              selectedIndex: _selectedIndex,
              onSelectIndex: _selectIndex,
            ),
            Expanded(
              child: SafeArea(child: body),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(
    BuildContext context,
    List<NavDestination> destinations,
    int index,
  ) {
    if (index == 0) return const HomeMeetingView();
    if (index == 1) return const QuranView();
    return const SettingsView();
  }
}
