import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../services/navigation_service.dart';
import 'admin_dashboard_screen.dart';
import 'admin_peminjaman_screen.dart';
import 'admin_kendaraan_screen.dart';
import 'admin_aset_screen.dart';
import 'admin_laporan_screen.dart';
import 'admin_profile_screen.dart';
import 'admin_disposisi_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => AdminShellState();
}

class AdminShellState extends State<AdminShell> {
  int _currentIndex = 0;
  final int _pendingCount = 5;
  final Map<int, Widget> _screenCache = {};
  final Set<int> _visitedIndices = {0};

  Widget _buildScreen(int index) {
    switch (index) {
      case 0:
        return const AdminDashboardScreen();
      case 1:
        return const AdminPeminjamanScreen();
      case 2:
        return const AdminKendaraanScreen();
      case 3:
        return AdminAsetScreen(onBack: () => setState(() => _currentIndex = 0));
      case 4:
        return const AdminLaporanScreen();
      case 5:
        return const AdminProfileScreen();
      case 6:
        return const AdminDisposisiScreen();
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  void initState() {
    super.initState();
    NavigationService.goHomeAdmin = goHome;
    NavigationService.goToTabAdmin = goToTab;
  }

  @override
  void dispose() {
    NavigationService.goHomeAdmin = null;
    NavigationService.goToTabAdmin = null;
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
    _visitedIndices.add(_currentIndex);
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentIndex != 0) {
          setState(() => _currentIndex = 0);
        }
      },
      child: Scaffold(
        body: Stack(
          children: List.generate(7, (i) {
            if (!_visitedIndices.contains(i)) return const SizedBox.shrink();
            _screenCache.putIfAbsent(i, () => _buildScreen(i));
            return Offstage(
              offstage: i != _currentIndex,
              child: _screenCache[i]!,
            );
          }),
        ),
        bottomNavigationBar: _AdminBottomNav(
          currentIndex: _currentIndex,
          pendingCount: _pendingCount,
          onTap: _onTap,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _AdminBottomNav extends StatelessWidget {
  final int currentIndex;
  final int pendingCount;
  final ValueChanged<int> onTap;

  const _AdminBottomNav({
    required this.currentIndex,
    required this.pendingCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _AdminNavItem(icon: Icons.dashboard_outlined, active: Icons.dashboard_rounded, label: 'Dashboard', index: 0, badge: 0),
      _AdminNavItem(icon: Icons.meeting_room_outlined, active: Icons.meeting_room_rounded, label: 'Peminjaman', index: 1, badge: pendingCount),
      _AdminNavItem(icon: Icons.directions_car_outlined, active: Icons.directions_car_rounded, label: 'Kendaraan', index: 2, badge: 0),
      _AdminNavItem(icon: Icons.inventory_2_outlined, active: Icons.inventory_2_rounded, label: 'Aset', index: 3, badge: 0),
      _AdminNavItem(icon: Icons.description_outlined, active: Icons.description_rounded, label: 'Surat', index: 6, badge: 0),
      _AdminNavItem(icon: Icons.manage_accounts_outlined, active: Icons.manage_accounts_rounded, label: 'Profil', index: 5, badge: 0),
    ];

    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(
          top: BorderSide(color: Color(0xFFE2EAF8), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A8A).withValues(alpha: 0.06),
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
              child: _AdminNavTile(
                item: item,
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

class _AdminNavItem {
  final IconData icon;
  final IconData active;
  final String label;
  final int index;
  final int badge;

  const _AdminNavItem({
    required this.icon,
    required this.active,
    required this.label,
    required this.index,
    required this.badge,
  });
}

class _AdminNavTile extends StatelessWidget {
  final _AdminNavItem item;
  final bool active;
  final VoidCallback onTap;

  const _AdminNavTile({
    required this.item,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Admin uses a slightly deeper blue accent
    const accent = AppColors.primaryDark;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: active
                      ? accent.withValues(alpha: 0.10)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Icon(
                  active ? item.active : item.icon,
                  size: 22,
                  color: active ? accent : const Color(0xFF94A3B8),
                ),
              ),
              if (item.badge > 0)
                Positioned(
                  top: 0,
                  right: 2,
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
                        item.badge > 9 ? '9+' : '${item.badge}',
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
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 220),
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 9.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              color: active ? accent : const Color(0xFF94A3B8),
              letterSpacing: active ? 0.1 : 0,
            ),
            child: Text(item.label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(height: 3),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: active ? 14 : 0,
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
