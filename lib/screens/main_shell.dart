import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../services/navigation_service.dart';
import 'dashboard_screen.dart';
import 'peminjaman_screen.dart';
import 'kendaraan_screen.dart';
import 'pengingat_screen.dart';
import 'laporan_kerusakan_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  late List<Widget> _screens;

  static const _navItems = [
    _NavItemData(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Beranda', index: 0),
    _NavItemData(icon: Icons.business_outlined, activeIcon: Icons.business_rounded, label: 'Peminjaman', index: 1, badge: 3),
    _NavItemData(icon: Icons.directions_car_outlined, activeIcon: Icons.directions_car_rounded, label: 'Kendaraan', index: 2),
    _NavItemData(icon: Icons.notifications_outlined, activeIcon: Icons.notifications_rounded, label: 'Pengingat', index: 3),
    _NavItemData(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profil', index: 5),
  ];

  @override
  void initState() {
    super.initState();
    NavigationService.goHomeUser = goHome;
    NavigationService.goToTabUser = goToTab;
    _screens = [
      const DashboardScreen(),
      const PeminjamanScreen(),
      const KendaraanScreen(),
      const PengingatScreen(),
      const LaporanKerusakanScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  void dispose() {
    NavigationService.goHomeUser = null;
    NavigationService.goToTabUser = null;
    super.dispose();
  }

  void goHome() => setState(() => _currentIndex = 0);
  void goToTab(int index) => setState(() => _currentIndex = index);

  void _onTap(int index) {
    if (index == _currentIndex) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentIndex != 0) {
          setState(() => _currentIndex = 0);
        }
      },
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _screens),
        bottomNavigationBar: _BottomNavBar(
          currentIndex: _currentIndex,
          onTap: _onTap,
          items: _navItems,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _NavItemData {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int index;
  final int badge;

  const _NavItemData({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.index,
    this.badge = 0,
  });
}

class _BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<_NavItemData> items;

  const _BottomNavBar({
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(
          top: BorderSide(color: Color(0xFFE8EDF5), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withValues(alpha: 0.04),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(
          top: 8,
          bottom: bottomPad + 8,
          left: 4,
          right: 4,
        ),
        child: Row(
          children: items.map((item) {
            final active = item.index == currentIndex;
            return Expanded(
              child: _NavTile(
                data: item,
                active: active,
                onTap: () => onTap(item.index),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final _NavItemData data;
  final bool active;
  final VoidCallback onTap;

  const _NavTile({
    required this.data,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const accent = AppColors.primary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon with animated pill background
          Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: active
                      ? accent.withValues(alpha: 0.10)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Icon(
                  active ? data.activeIcon : data.icon,
                  size: 22,
                  color: active ? accent : const Color(0xFF94A3B8),
                ),
              ),
              // Badge
              if (data.badge > 0)
                Positioned(
                  top: 0,
                  right: 4,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        data.badge > 9 ? '9+' : '${data.badge}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          // Label
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 220),
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              color: active ? accent : const Color(0xFF94A3B8),
              letterSpacing: active ? 0.1 : 0,
            ),
            child: Text(data.label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          // Active dot indicator
          const SizedBox(height: 3),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: active ? 16 : 0,
            height: active ? 3 : 0,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ],
      ),
    );
  }
}
