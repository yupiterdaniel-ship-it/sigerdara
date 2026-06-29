import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../services/navigation_service.dart';
import '../services/database_service.dart';
import 'notifikasi_screen.dart';
import 'aset_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final SupabaseClient _client = Supabase.instance.client;

  bool _loading = true;
  String _namaUser = 'Pegawai';
  String _unitUser = 'Divisi Rumah Tangga';

  int _totalPeminjamanGedung = 0;
  int _totalKendaraan = 0;
  int _totalAset = 0;
  int _menungguPersetujuan = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final user = _client.auth.currentUser;
      if (user != null) {
        final profile = await _client
            .from('profiles')
            .select('nama, jabatan')
            .eq('id', user.id)
            .maybeSingle();
        final stats = await DatabaseService.getDashboardStats();
        if (!mounted) return;
        if (profile != null) {
          final nama = (profile['nama'] ?? '').toString().trim();
          final jabatan = (profile['jabatan'] ?? '').toString().trim();
          _namaUser = nama.isEmpty ? 'Pegawai' : nama;
          _unitUser = jabatan.isEmpty || jabatan == 'null'
              ? 'Divisi Rumah Tangga'
              : jabatan;
        }
        _totalPeminjamanGedung = stats['peminjaman_gedung'] ?? 0;
        _totalKendaraan = stats['total_kendaraan'] ?? 0;
        _totalAset = stats['total_aset'] ?? 0;
        _menungguPersetujuan = stats['menunggu_persetujuan'] ?? 0;
      }
    } catch (_) {}
    await Future.delayed(const Duration(milliseconds: 450));
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _refreshDashboard() async {
    setState(() => _loading = true);
    await _loadDashboardData();
  }

  String get _salam {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour < 11) return 'Pagi';
    if (hour >= 11 && hour < 15) return 'Siang';
    if (hour >= 15 && hour < 18) return 'Sore';
    return 'Malam';
  }


  String get _teksMenunggu {
    if (_menungguPersetujuan == 0) return 'Semua pengajuan kamu sudah tertangani';
    return '$_menungguPersetujuan pengajuan masih menunggu persetujuan';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F3F5),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refreshDashboard,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Shopee-style compact sticky header ─────────────────────────
            SliverAppBar(
              expandedHeight: 118,
              pinned: true,
              elevation: 0,
              backgroundColor: const Color(0xFF0D2260),
              automaticallyImplyLeading: false,
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: _buildHeader(),
              ),
            ),
            // ── Content ────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _loading ? _buildSkeleton() : _buildContent(context),
            ),
          ],
        ),
      ),
    );
  }

  // ── Shopee-style header: avatar + greeting + search bar ───────────────────

  Widget _buildHeader() {
    final parts = _namaUser.trim().split(' ');
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : _namaUser.isNotEmpty
            ? _namaUser[0].toUpperCase()
            : 'P';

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
          // Decorative circles (subtle)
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
          Positioned(
            left: -15,
            bottom: -20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.03),
              ),
            ),
          ),
          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: avatar + greeting + notification bell
                  Row(
                    children: [
                      // Avatar with initials
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.30),
                              width: 1.5),
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Selamat $_salam, ${_namaUser.split(' ').first}',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                height: 1.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              _unitUser,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 10,
                                color: Colors.white.withValues(alpha: 0.60),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      // Notification bell
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Material(
                            color: Colors.white.withValues(alpha: 0.13),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const NotifikasiScreen()),
                              ),
                              child: const SizedBox(
                                width: 36,
                                height: 36,
                                child: Icon(Icons.notifications_none_rounded,
                                    color: Colors.white, size: 20),
                              ),
                            ),
                          ),
                          if (_menungguPersetujuan > 0)
                            Positioned(
                              top: -2,
                              right: -2,
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: AppColors.error,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white, width: 1.5),
                                ),
                                child: Center(
                                  child: Text(
                                    _menungguPersetujuan > 9
                                        ? '9+'
                                        : '$_menungguPersetujuan',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Shopee-style search bar
                  GestureDetector(
                    onTap: () => _showSearch(context),
                    child: Container(
                      height: 38,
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
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Cari gedung, kendaraan, aset...',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              color: AppColors.textTertiary,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            width: 1,
                            height: 18,
                            color: AppColors.border,
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.tune_rounded,
                              size: 16, color: AppColors.primary),
                        ],
                      ),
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

  // ── Skeleton loading ────────────────────────────────────────────────────────

  Widget _buildSkeleton() {
    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(14),
          child: const Column(
            children: [
              SkeletonBox(width: double.infinity, height: 84),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(width: 80, height: 15),
              const SizedBox(height: 14),
              Row(
                children: List.generate(
                    4,
                    (i) => Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: i < 3 ? 10 : 0),
                            child: const SkeletonBox(
                                width: double.infinity, height: 72),
                          ),
                        )),
              ),
              const SizedBox(height: 10),
              Row(
                children: List.generate(
                    4,
                    (i) => Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: i < 3 ? 10 : 0),
                            child: const SkeletonBox(
                                width: double.infinity, height: 72),
                          ),
                        )),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          color: Colors.white,
          height: 120,
        ),
      ],
    );
  }

  // ── Main Shopee-like content ────────────────────────────────────────────────

  Widget _buildContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),

        // ─── 1. Status Banner (like Shopee order status) ───────────────
        _StatusBannerCard(
          text: _teksMenunggu,
          count: _menungguPersetujuan,
          totalGedung: _totalPeminjamanGedung,
          totalKendaraan: _totalKendaraan,
          onTap: () => NavigationService.goToTabUser?.call(1),
        ),

        const SizedBox(height: 8),

        // ─── 2. Kategori Layanan (Shopee category grid) ─────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Layanan',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),
              _ShopeeGrid(
                items: [
                  _GridItem(
                    icon: Icons.business_rounded,
                    label: 'Ajukan\nGedung',
                    color: AppColors.primary,
                    onTap: () => NavigationService.goToTabUser?.call(1),
                  ),
                  _GridItem(
                    icon: Icons.directions_car_rounded,
                    label: 'Pinjam\nKendaraan',
                    color: const Color(0xFF059669),
                    onTap: () => NavigationService.goToTabUser?.call(2),
                  ),
                  _GridItem(
                    icon: Icons.inventory_2_rounded,
                    label: 'Lihat\nAset',
                    color: const Color(0xFF7C3AED),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (ctx) =>
                                AsetScreen(onBack: () => Navigator.pop(ctx)))),
                  ),
                  _GridItem(
                    icon: Icons.warning_amber_rounded,
                    label: 'Lapor\nRusak',
                    color: AppColors.error,
                    onTap: () => NavigationService.goToTabUser?.call(4),
                  ),
                  _GridItem(
                    icon: Icons.notifications_active_rounded,
                    label: 'Pengingat',
                    color: const Color(0xFFD97706),
                    onTap: () => NavigationService.goToTabUser?.call(3),
                  ),
                  _GridItem(
                    icon: Icons.history_rounded,
                    label: 'Riwayat',
                    color: AppColors.info,
                    onTap: () => NavigationService.goToTabUser?.call(1),
                  ),
                  _GridItem(
                    icon: Icons.directions_car_rounded,
                    label: 'Kendaraan\nDinas',
                    color: const Color(0xFF059669),
                    onTap: () => NavigationService.goToTabUser?.call(2),
                  ),
                  _GridItem(
                    icon: Icons.person_rounded,
                    label: 'Profil\nSaya',
                    color: const Color(0xFF6366F1),
                    onTap: () => NavigationService.goToTabUser?.call(5),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // ─── 3. Statistik horizontal scroll (like Shopee flash sale) ─────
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
                        'Statistik Saya',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => NavigationService.goToTabUser?.call(1),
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
                    _StatScrollCard(
                        label: 'Peminjaman\nGedung',
                        value: '$_totalPeminjamanGedung',
                        icon: Icons.business_rounded,
                        color: AppColors.primary),
                    _StatScrollCard(
                        label: 'Kendaraan\nTersedia',
                        value: '$_totalKendaraan',
                        icon: Icons.directions_car_rounded,
                        color: const Color(0xFF059669)),
                    _StatScrollCard(
                        label: 'Total\nAset',
                        value: '$_totalAset',
                        icon: Icons.inventory_2_rounded,
                        color: const Color(0xFF7C3AED)),
                    _StatScrollCard(
                        label: 'Menunggu\nPersetujuan',
                        value: '$_menungguPersetujuan',
                        icon: Icons.hourglass_top_rounded,
                        color: AppColors.warning),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // ─── 4. Aktivitas Terkini (like Shopee order list) ────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Aktivitas Terkini',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A)),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => NavigationService.goToTabUser?.call(1),
                    child: const Text(
                      'Lihat Semua >',
                      style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ..._recentActivities.map((a) => _ShopeeActivityRow(data: a)),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // ─── 5. Pengingat Jadwal ──────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Pengingat Jadwal',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A)),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => NavigationService.goToTabUser?.call(3),
                    child: const Text(
                      'Lihat Semua >',
                      style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ..._reminders.map((r) => _ShopeeReminderRow(data: r)),
            ],
          ),
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  void _showSearch(BuildContext context) {
    showSearch(context: context, delegate: _GlobalSearch());
  }

  final List<Map<String, dynamic>> _recentActivities = [
    {
      'icon': Icons.business,
      'title': 'Peminjaman Ruang Abung',
      'sub': 'Menunggu persetujuan admin',
      'status': 'Menunggu',
      'color': AppColors.warning,
    },
    {
      'icon': Icons.directions_car,
      'title': 'Kendaraan dinas',
      'sub': 'Cek ketersediaan unit kendaraan',
      'status': 'Aktif',
      'color': AppColors.success,
    },
    {
      'icon': Icons.build,
      'title': 'Servis aset berkala',
      'sub': 'Jadwal pemeliharaan rutin',
      'status': 'Info',
      'color': AppColors.info,
    },
  ];

  final List<Map<String, dynamic>> _reminders = [
    {
      'icon': Icons.receipt_long,
      'title': 'Pajak Kendaraan',
      'date': 'Pantau jatuh tempo kendaraan dinas',
      'days': 8,
      'color': AppColors.warning,
    },
    {
      'icon': Icons.build_circle,
      'title': 'Servis Rutin',
      'date': 'Cek jadwal pemeliharaan aset',
      'days': 13,
      'color': AppColors.info,
    },
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
// STATUS BANNER (like Shopee order status bar)
// ─────────────────────────────────────────────────────────────────────────────

class _StatusBannerCard extends StatelessWidget {
  final String text;
  final int count;
  final int totalGedung;
  final int totalKendaraan;
  final VoidCallback onTap;

  const _StatusBannerCard({
    required this.text,
    required this.count,
    required this.totalGedung,
    required this.totalKendaraan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasPending = count > 0;
    final Color accent = hasPending ? AppColors.warning : AppColors.success;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            // Status row
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: accent.withValues(alpha: 0.20)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                        hasPending
                            ? Icons.hourglass_top_rounded
                            : Icons.check_circle_rounded,
                        color: accent,
                        size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasPending ? 'Perlu Dipantau' : 'Status Aman',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: accent),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          text,
                          style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              color: Color(0xFF64748B),
                              height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: accent),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Quick stats row (like Shopee's order count tabs)
            Row(
              children: [
                _BannerStat(
                    icon: Icons.business_rounded,
                    label: 'Peminjaman',
                    value: '$totalGedung',
                    color: AppColors.primary),
                _VertDivider(),
                _BannerStat(
                    icon: Icons.directions_car_rounded,
                    label: 'Kendaraan',
                    value: '$totalKendaraan',
                    color: const Color(0xFF059669)),
                _VertDivider(),
                _BannerStat(
                    icon: Icons.hourglass_top_rounded,
                    label: 'Menunggu',
                    value: '$count',
                    color: AppColors.warning),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _BannerStat(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 4),
              Text(
                value,
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: color,
                    height: 1),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(label,
              style: const TextStyle(
                  fontFamily: 'Inter', fontSize: 10, color: Color(0xFF94A3B8))),
        ],
      ),
    );
  }
}

class _VertDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 36, color: const Color(0xFFE2E8F0));
}

// ─────────────────────────────────────────────────────────────────────────────
// SHOPEE CATEGORY GRID
// ─────────────────────────────────────────────────────────────────────────────

class _GridItem {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _GridItem(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});
}

class _ShopeeGrid extends StatelessWidget {
  final List<_GridItem> items;

  const _ShopeeGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: items
              .take(4)
              .map((item) => Expanded(child: _ShopeeGridTile(item: item)))
              .toList(),
        ),
        if (items.length > 4) ...[
          const SizedBox(height: 4),
          Row(
            children: items
                .skip(4)
                .take(4)
                .map((item) => Expanded(child: _ShopeeGridTile(item: item)))
                .toList(),
          ),
        ],
      ],
    );
  }
}

class _ShopeeGridTile extends StatelessWidget {
  final _GridItem item;

  const _ShopeeGridTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Column(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: item.color.withValues(alpha: 0.18)),
              ),
              child: Icon(item.icon, color: item.color, size: 26),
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
// HORIZONTAL SCROLL STAT CARD
// ─────────────────────────────────────────────────────────────────────────────

class _StatScrollCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatScrollCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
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
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHOPEE-STYLE ACTIVITY ROW
// ─────────────────────────────────────────────────────────────────────────────

class _ShopeeActivityRow extends StatelessWidget {
  final Map<String, dynamic> data;

  const _ShopeeActivityRow({required this.data});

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
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(data['icon'] as IconData, color: color, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['title'] as String,
                    style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A))),
                const SizedBox(height: 2),
                Text(data['sub'] as String,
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
            padding:
                const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              data['status'] as String,
              style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: color),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHOPEE-STYLE REMINDER ROW
// ─────────────────────────────────────────────────────────────────────────────

class _ShopeeReminderRow extends StatelessWidget {
  final Map<String, dynamic> data;

  const _ShopeeReminderRow({required this.data});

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
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(data['icon'] as IconData, color: color, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['title'] as String,
                    style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A))),
                const SizedBox(height: 2),
                Text(data['date'] as String,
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
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${data['days']}h',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: color),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// GLOBAL SEARCH
// ─────────────────────────────────────────────────────────────────────────────

class _GlobalSearch extends SearchDelegate {
  @override
  ThemeData appBarTheme(BuildContext context) => ThemeData(
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        inputDecorationTheme:
            const InputDecorationTheme(hintStyle: TextStyle(color: Colors.white54)),
        textTheme: const TextTheme(
          titleLarge: TextStyle(color: Colors.white, fontFamily: 'Poppins'),
        ),
      );

  final List<String> _allItems = [
    'Ruang Abung',
    'Ruang Sungkai',
    'Balai Keratun Lt. 3',
    'R. Rapat Utama',
    'Toyota Innova B 1234 XY',
    'Honda CRV B 5678 AB',
    'Mitsubishi Pajero B 9999 ZZ',
    'AC Ruang 201',
    'AC Ruang 202',
    'Genset Utama',
    'Printer Canon A3',
  ];

  @override
  List<Widget> buildActions(BuildContext context) =>
      [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null));

  @override
  Widget buildResults(BuildContext context) => _buildList();

  @override
  Widget buildSuggestions(BuildContext context) => _buildList();

  Widget _buildList() {
    final results = query.isEmpty
        ? _allItems
        : _allItems
            .where((s) => s.toLowerCase().contains(query.toLowerCase()))
            .toList();

    if (results.isEmpty) {
      return const EmptyState(
          icon: Icons.search_off,
          title: 'Tidak ditemukan',
          subtitle: 'Coba kata kunci lain');
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      separatorBuilder: (_, __) =>
          const Divider(height: 1, color: AppColors.divider),
      itemBuilder: (_, i) => ListTile(
        leading: const Icon(Icons.search, color: AppColors.primary),
        title: Text(results[i], style: AppTextStyles.body),
      ),
    );
  }
}