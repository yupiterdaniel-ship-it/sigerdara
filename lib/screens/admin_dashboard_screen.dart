import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

import '../services/navigation_service.dart';
import 'notifikasi_screen.dart';
import 'admin_persetujuan_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  bool _loading = true;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) {
        setState(() => _loading = false);
        _fadeCtrl.forward();
      }
    });
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  String get _tanggalHariIni {
    final now = DateTime.now();
    const hari = [
      'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
    ];
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${hari[now.weekday - 1]}, ${now.day} ${bulan[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F3F5),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          setState(() => _loading = true);
          await Future.delayed(const Duration(milliseconds: 700));
          if (mounted) {
            setState(() => _loading = false);
            _fadeCtrl.forward(from: 0);
          }
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Shopee-style compact admin header ──────────────────────────
            SliverAppBar(
              expandedHeight: 130,
              pinned: true,
              elevation: 0,
              backgroundColor: const Color(0xFF0D2260),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined,
                      color: Colors.white, size: 22),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const NotifikasiScreen()),
                  ),
                ),
                const SizedBox(width: 4),
              ],
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: _buildAdminHeader(),
              ),
            ),
            // ── Body ───────────────────────────────────────────────────────
            _loading
                ? SliverFillRemaining(child: _buildSkeleton())
                : SliverFadeTransition(
                    opacity: _fadeAnim,
                    sliver: SliverToBoxAdapter(
                        child: _buildContent(context)),
                  ),
          ],
        ),
      ),
    );
  }

  // ── Admin header: badge + title + search bar ────────────────────────────────

  Widget _buildAdminHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0D2260), Color(0xFF1D4ED8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -25,
            top: -25,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              // Right padding accounts for notification button in action bar
              padding: const EdgeInsets.fromLTRB(14, 10, 60, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: badge + active chip
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.18)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.admin_panel_settings_rounded,
                                color: Colors.white, size: 13),
                            const SizedBox(width: 5),
                            const Text('ADMIN',
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 1.0)),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                              color: AppColors.success.withValues(alpha: 0.30)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                    color: AppColors.success,
                                    shape: BoxShape.circle)),
                            const SizedBox(width: 4),
                            const Text('Aktif',
                                style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.success)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Panel Administrator',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white),
                  ),
                  Text(
                    _tanggalHariIni,
                    style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        color: Colors.white.withValues(alpha: 0.60)),
                  ),
                  const SizedBox(height: 10),
                  // Shopee-style search bar
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded,
                            size: 16, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Cari peminjaman, kendaraan, aset...',
                          style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              color: AppColors.textTertiary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Skeleton ────────────────────────────────────────────────────────────────

  Widget _buildSkeleton() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          Container(color: Colors.white, height: 110),
          const SizedBox(height: 8),
          Container(color: Colors.white, height: 200),
          const SizedBox(height: 8),
          Container(color: Colors.white, height: 220),
        ],
      ),
    );
  }

  // ── Main content ────────────────────────────────────────────────────────────

  Widget _buildContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),

        // ─── 1. Statistik horizontal scroll ───────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 14, 0, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Statistik Hari Ini',
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A)),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => NavigationService.goToTabAdmin?.call(1),
                      child: const Text(
                        'Lihat Detail >',
                        style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(right: 16),
                  children: [
                    _AdminStatScrollCard(
                        label: 'Menunggu\nPersetujuan',
                        value: '5',
                        icon: Icons.hourglass_top_rounded,
                        color: AppColors.warning,
                        onTap: () =>
                            NavigationService.goToTabAdmin?.call(1)),
                    _AdminStatScrollCard(
                        label: 'Disetujui\nHari Ini',
                        value: '18',
                        icon: Icons.check_circle_rounded,
                        color: AppColors.success,
                        onTap: () {}),
                    _AdminStatScrollCard(
                        label: 'Kendaraan\nAktif',
                        value: '12',
                        icon: Icons.directions_car_rounded,
                        color: AppColors.info,
                        onTap: () =>
                            NavigationService.goToTabAdmin?.call(2)),
                    _AdminStatScrollCard(
                        label: 'Total\nAset',
                        value: '47',
                        icon: Icons.inventory_2_rounded,
                        color: AppColors.primary,
                        onTap: () =>
                            NavigationService.goToTabAdmin?.call(3)),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // ─── 2. Admin menu grid (Shopee category) ─────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Menu Admin',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 12),
              _AdminMenuGrid(
                items: [
                  _AdminMenuItem(
                      icon: Icons.meeting_room_rounded,
                      label: 'Peminjaman',
                      color: AppColors.primary,
                      badge: 5,
                      onTap: () => NavigationService.goToTabAdmin?.call(1)),
                  _AdminMenuItem(
                      icon: Icons.task_alt_rounded,
                      label: 'Persetujuan',
                      color: AppColors.success,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const AdminPersetujuanScreen()))),
                  _AdminMenuItem(
                      icon: Icons.directions_car_rounded,
                      label: 'Kendaraan',
                      color: AppColors.info,
                      onTap: () => NavigationService.goToTabAdmin?.call(2)),
                  _AdminMenuItem(
                      icon: Icons.inventory_2_rounded,
                      label: 'Aset',
                      color: const Color(0xFF7C3AED),
                      onTap: () => NavigationService.goToTabAdmin?.call(3)),
                  _AdminMenuItem(
                      icon: Icons.description_rounded,
                      label: 'Surat',
                      color: const Color(0xFF0891B2),
                      onTap: () => NavigationService.goToTabAdmin?.call(6)),
                  _AdminMenuItem(
                      icon: Icons.bar_chart_rounded,
                      label: 'Laporan',
                      color: const Color(0xFFD97706),
                      onTap: () => NavigationService.goToTabAdmin?.call(4)),
                  _AdminMenuItem(
                      icon: Icons.group_rounded,
                      label: 'Pegawai',
                      color: const Color(0xFF6366F1),
                      onTap: () => NavigationService.goToTabAdmin?.call(5)),
                  _AdminMenuItem(
                      icon: Icons.manage_accounts_rounded,
                      label: 'Profil',
                      color: const Color(0xFF334155),
                      onTap: () => NavigationService.goToTabAdmin?.call(5)),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // ─── 3. Pending orders (like Shopee order tab) ────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Menunggu Persetujuan',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A)),
                    ),
                  ),
                  // Pending count badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.warningSurface,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                          color: AppColors.warning.withValues(alpha: 0.35)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                                color: AppColors.warning,
                                shape: BoxShape.circle)),
                        const SizedBox(width: 4),
                        const Text('5 pending',
                            style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.warning)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ..._pendingItems
                  .map((item) => _PendingOrderRow(
                      data: item,
                      onTap: () =>
                          NavigationService.goToTabAdmin?.call(1)))
                  ,
              const SizedBox(height: 10),
              // CTA button (like Shopee's "Checkout")
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AdminPersetujuanScreen()),
                  ),
                  icon: const Icon(Icons.task_alt_rounded, size: 16),
                  label: const Text('Proses Semua Permintaan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.warning,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    textStyle: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // ─── 4. Aktivitas terbaru ─────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Aktivitas Terbaru',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 4),
              ..._activityLog.map((a) => _AdminActivityRow(data: a)),
            ],
          ),
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  final List<Map<String, dynamic>> _pendingItems = [
    {
      'nama': 'Drs. Budi Santoso',
      'jenis': 'Gedung Serba Guna',
      'tgl': '10 Apr 2026',
      'type': 'gedung'
    },
    {
      'nama': 'Hj. Ratna Wulandari',
      'jenis': 'Toyota Innova — B 1234 XY',
      'tgl': '11 Apr 2026',
      'type': 'kendaraan'
    },
    {
      'nama': 'M. Rizal, S.Kom',
      'jenis': 'Ruang Rapat Lt. 2',
      'tgl': '12 Apr 2026',
      'type': 'gedung'
    },
  ];

  final List<Map<String, dynamic>> _activityLog = [
    {
      'action': 'Peminjaman Disetujui',
      'detail': 'Balai Keratun Lt. 3 — Siti Rahayu',
      'time': '2 jam lalu',
      'icon': Icons.check_circle_rounded,
      'color': AppColors.success,
    },
    {
      'action': 'Kendaraan Ditambahkan',
      'detail': 'Mitsubishi Pajero — BE 5678 ZZ',
      'time': '5 jam lalu',
      'icon': Icons.directions_car_rounded,
      'color': AppColors.info,
    },
    {
      'action': 'Peminjaman Ditolak',
      'detail': 'Ruang Pertemuan — Agus Salim',
      'time': 'Kemarin',
      'icon': Icons.cancel_rounded,
      'color': AppColors.error,
    },
    {
      'action': 'Aset Diperbarui',
      'detail': 'Laptop Dell XPS — SN-20241',
      'time': 'Kemarin',
      'icon': Icons.edit_rounded,
      'color': AppColors.warning,
    },
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
// ADMIN STAT SCROLL CARD
// ─────────────────────────────────────────────────────────────────────────────

class _AdminStatScrollCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _AdminStatScrollCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 128,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.18)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: color),
                const Spacer(),
                Text(
                  value,
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: color,
                      height: 1),
                ),
              ],
            ),
            const Spacer(),
            Text(
              label,
              style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10.5,
                  color: Color(0xFF64748B),
                  height: 1.35),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ADMIN MENU GRID (Shopee-style category icons)
// ─────────────────────────────────────────────────────────────────────────────

class _AdminMenuItem {
  final IconData icon;
  final String label;
  final Color color;
  final int badge;
  final VoidCallback onTap;

  const _AdminMenuItem(
      {required this.icon,
      required this.label,
      required this.color,
      this.badge = 0,
      required this.onTap});
}

class _AdminMenuGrid extends StatelessWidget {
  final List<_AdminMenuItem> items;

  const _AdminMenuGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: items
              .take(4)
              .map((item) => Expanded(child: _AdminMenuTile(item: item)))
              .toList(),
        ),
        if (items.length > 4) ...[
          const SizedBox(height: 4),
          Row(
            children: items
                .skip(4)
                .take(4)
                .map((item) => Expanded(child: _AdminMenuTile(item: item)))
                .toList(),
          ),
        ],
      ],
    );
  }
}

class _AdminMenuTile extends StatelessWidget {
  final _AdminMenuItem item;

  const _AdminMenuTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: item.color.withValues(alpha: 0.18)),
                  ),
                  child: Icon(item.icon, color: item.color, size: 26),
                ),
                if (item.badge > 0)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        '${item.badge}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              item.label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF334155),
                height: 1.3,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PENDING ORDER ROW (Shopee-style order item)
// ─────────────────────────────────────────────────────────────────────────────

class _PendingOrderRow extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onTap;

  const _PendingOrderRow({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isGedung = data['type'] == 'gedung';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: const BoxDecoration(
          border:
              Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.warningSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: AppColors.warning.withValues(alpha: 0.20)),
              ),
              child: Icon(
                  isGedung
                      ? Icons.business_rounded
                      : Icons.directions_car_rounded,
                  color: AppColors.warning,
                  size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['nama'] as String,
                      style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0F172A)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(data['jenis'] as String,
                      style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          color: Color(0xFF94A3B8)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(data['tgl'] as String,
                    style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        color: Color(0xFF94A3B8))),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.warningSurface,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.30)),
                  ),
                  child: const Text('Pending',
                      style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ADMIN ACTIVITY ROW
// ─────────────────────────────────────────────────────────────────────────────

class _AdminActivityRow extends StatelessWidget {
  final Map<String, dynamic> data;

  const _AdminActivityRow({required this.data});

  @override
  Widget build(BuildContext context) {
    final color = data['color'] as Color;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: const BoxDecoration(
        border:
            Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(data['icon'] as IconData, color: color, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['action'] as String,
                    style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A))),
                const SizedBox(height: 2),
                Text(data['detail'] as String,
                    style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        color: Color(0xFF94A3B8)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(data['time'] as String,
                style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    color: Color(0xFF64748B))),
          ),
        ],
      ),
    );
  }
}
