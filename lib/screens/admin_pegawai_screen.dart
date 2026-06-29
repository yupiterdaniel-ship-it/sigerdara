import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../services/database_service.dart';

class AdminPegawaiScreen extends StatefulWidget {
  const AdminPegawaiScreen({super.key});

  @override
  State<AdminPegawaiScreen> createState() => _AdminPegawaiScreenState();
}

class _AdminPegawaiScreenState extends State<AdminPegawaiScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  bool _loading = true;
  String? _error;
  String _searchQuery = '';
  List<Map<String, dynamic>> _pegawaiList = [];

  @override
  void initState() {
    super.initState();
    _loadPegawai();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPegawai() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await DatabaseService.getPegawaiProfiles();
      if (!mounted) return;
      setState(() {
        _pegawaiList = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredPegawai {
    if (_searchQuery.trim().isEmpty) return _pegawaiList;
    final q = _searchQuery.toLowerCase();
    return _pegawaiList.where((p) {
      final nama = (p['nama'] ?? '').toString().toLowerCase();
      final email = (p['email'] ?? '').toString().toLowerCase();
      final nip = (p['nip'] ?? '').toString().toLowerCase();
      final jabatan = (p['jabatan'] ?? '').toString().toLowerCase();
      final status = (p['status'] ?? '').toString().toLowerCase();
      return nama.contains(q) ||
          email.contains(q) ||
          nip.contains(q) ||
          jabatan.contains(q) ||
          status.contains(q);
    }).toList();
  }

  String _formatTanggal(dynamic value) {
    if (value == null) return '-';
    try {
      final dt = DateTime.parse(value.toString()).toLocal();
      return '${dt.day.toString().padLeft(2, '0')}/'
          '${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return '-';
    }
  }

  int get _totalAktif => _pegawaiList
      .where(
        (p) => (p['status'] ?? 'aktif').toString().toLowerCase() == 'aktif',
      )
      .length;

  int get _totalNonaktif => _pegawaiList.length - _totalAktif;

  Future<void> _ubahStatusPegawai(Map<String, dynamic> data) async {
    final id = data['id']?.toString();
    if (id == null || id.isEmpty || id == 'null') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID pegawai tidak ditemukan'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final currentStatus = (data['status'] ?? 'aktif').toString().toLowerCase();
    final newStatus = currentStatus == 'aktif' ? 'nonaktif' : 'aktif';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          newStatus == 'aktif' ? 'Aktifkan Pegawai' : 'Nonaktifkan Pegawai',
          style: AppTextStyles.h3,
        ),
        content: Text(
          newStatus == 'aktif'
              ? 'Aktifkan kembali akun "${data['nama']}"?'
              : 'Nonaktifkan akun "${data['nama']}"?',
          style: AppTextStyles.bodySmall,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal', style: AppTextStyles.bodySmall),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: newStatus == 'aktif'
                  ? AppColors.success
                  : AppColors.error,
            ),
            child: Text(
              newStatus == 'aktif' ? 'Aktifkan' : 'Nonaktifkan',
              style: AppTextStyles.button,
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await DatabaseService.updateStatusPegawai(userId: id, status: newStatus);
      if (!mounted) return;
      await _loadPegawai();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus == 'aktif'
                ? 'Pegawai berhasil diaktifkan'
                : 'Pegawai berhasil dinonaktifkan',
          ),
          backgroundColor: newStatus == 'aktif'
              ? AppColors.success
              : AppColors.error,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  void _showDetailPegawai(Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _DetailPegawaiSheet(
        data: data,
        tanggal: _formatTanggal(data['created_at']),
        onUbahStatus: () {
          Navigator.pop(context);
          _ubahStatusPegawai(data);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredPegawai;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.primaryDark,
            automaticallyImplyLeading: false,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Manajemen Pegawai',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: _loadPegawai,
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(52),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: Colors.white,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Cari nama, NIP, jabatan...',
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: Colors.white54,
                      size: 18,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear_rounded,
                              color: Colors.white54,
                              size: 16,
                            ),
                            onPressed: () => setState(() {
                              _searchCtrl.clear();
                              _searchQuery = '';
                            }),
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.12),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.white38),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : _error != null
            ? RefreshIndicator(
                onRefresh: _loadPegawai,
                child: ListView(
                  children: [
                    const SizedBox(height: 60),
                    EmptyState(
                      icon: Icons.error_outline_rounded,
                      title: 'Gagal memuat data',
                      subtitle: 'Cek koneksi internet Anda',
                      actionLabel: 'Coba Lagi',
                      onAction: _loadPegawai,
                    ),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: _loadPegawai,
                child: CustomScrollView(
                  slivers: [
                    // ── Stats bar ──────────────────────────────────
                    SliverToBoxAdapter(
                      child: Container(
                        color: AppColors.primaryDark,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        child: Row(
                          children: [
                            _StatPill(
                              label: 'Total',
                              value: '${_pegawaiList.length}',
                              color: Colors.white,
                              bg: Colors.white.withValues(alpha: 0.15),
                            ),
                            const SizedBox(width: 8),
                            _StatPill(
                              label: 'Aktif',
                              value: '$_totalAktif',
                              color: const Color(0xFF6EE7B7),
                              bg: AppColors.success.withValues(alpha: 0.2),
                            ),
                            const SizedBox(width: 8),
                            _StatPill(
                              label: 'Nonaktif',
                              value: '$_totalNonaktif',
                              color: const Color(0xFFFCA5A5),
                              bg: AppColors.error.withValues(alpha: 0.2),
                            ),
                            const Spacer(),
                            Text(
                              '${filtered.length} ditampilkan',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.55),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ── List ───────────────────────────────────────
                    if (filtered.isEmpty)
                      SliverFillRemaining(
                        child: EmptyState(
                          icon: Icons.person_search_outlined,
                          title: 'Tidak ada pegawai',
                          subtitle: _searchQuery.isNotEmpty
                              ? 'Tidak ditemukan untuk "$_searchQuery"'
                              : 'Belum ada data pegawai',
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.all(16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => _PegawaiRow(
                              data: filtered[i],
                              tanggal: _formatTanggal(
                                filtered[i]['created_at'],
                              ),
                              onTap: () => _showDetailPegawai(filtered[i]),
                              onUbahStatus: () =>
                                  _ubahStatusPegawai(filtered[i]),
                            ),
                            childCount: filtered.length,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color bg;

  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
              height: 1,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              color: color.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _PegawaiRow extends StatelessWidget {
  final Map<String, dynamic> data;
  final String tanggal;
  final VoidCallback onTap;
  final VoidCallback onUbahStatus;

  const _PegawaiRow({
    required this.data,
    required this.tanggal,
    required this.onTap,
    required this.onUbahStatus,
  });

  @override
  Widget build(BuildContext context) {
    final nama = (data['nama'] ?? '-').toString();
    final email = (data['email'] ?? '-').toString();
    final nip = (data['nip'] ?? '-').toString();
    final jabatan = (data['jabatan'] ?? '-').toString();
    final status = (data['status'] ?? 'aktif').toString().toLowerCase();
    final isAktif = status == 'aktif';

    final initials = nama.isNotEmpty
        ? nama.trim().split(' ').take(2).map((w) => w[0].toUpperCase()).join()
        : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      child: Material(
        color: AppColors.surface,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isAktif
                        ? AppColors.primarySurface
                        : AppColors.surfaceVariant,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isAktif
                          ? AppColors.primary.withValues(alpha: 0.2)
                          : AppColors.border,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isAktif
                            ? AppColors.primary
                            : AppColors.textTertiary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              nama,
                              style: AppTextStyles.h4,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          StatusBadge(
                            label: isAktif ? 'Aktif' : 'Nonaktif',
                            color: isAktif
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        jabatan == '-' || jabatan == 'null' ? email : jabatan,
                        style: AppTextStyles.caption.copyWith(fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        nip == '-' || nip == 'null' ? email : 'NIP $nip',
                        style: AppTextStyles.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Action
                PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    size: 18,
                    color: AppColors.textTertiary,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'detail',
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded, size: 16),
                          const SizedBox(width: 10),
                          Text('Lihat Detail', style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'status',
                      child: Row(
                        children: [
                          Icon(
                            isAktif
                                ? Icons.block_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 16,
                            color: isAktif
                                ? AppColors.error
                                : AppColors.success,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            isAktif ? 'Nonaktifkan' : 'Aktifkan',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: isAktif
                                  ? AppColors.error
                                  : AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (v) {
                    if (v == 'detail') onTap();
                    if (v == 'status') onUbahStatus();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _DetailPegawaiSheet extends StatelessWidget {
  final Map<String, dynamic> data;
  final String tanggal;
  final VoidCallback onUbahStatus;

  const _DetailPegawaiSheet({
    required this.data,
    required this.tanggal,
    required this.onUbahStatus,
  });

  @override
  Widget build(BuildContext context) {
    final nama = (data['nama'] ?? '-').toString();
    final email = (data['email'] ?? '-').toString();
    final role = (data['role'] ?? '-').toString();
    final nip = (data['nip'] ?? '-').toString();
    final jabatan = (data['jabatan'] ?? '-').toString();
    final status = (data['status'] ?? 'aktif').toString().toLowerCase();
    final isAktif = status == 'aktif';

    final initials = nama.isNotEmpty
        ? nama.trim().split(' ').take(2).map((w) => w[0].toUpperCase()).join()
        : '?';

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 3,
            decoration: BoxDecoration(
              color: AppColors.borderStrong,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // Avatar + Name
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: isAktif
                  ? AppColors.primarySurface
                  : AppColors.surfaceVariant,
              shape: BoxShape.circle,
              border: Border.all(
                color: isAktif
                    ? AppColors.primary.withValues(alpha: 0.25)
                    : AppColors.border,
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                initials,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isAktif ? AppColors.primary : AppColors.textTertiary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(nama, style: AppTextStyles.h2, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            email,
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          StatusBadge(
            label: isAktif ? 'Aktif' : 'Nonaktif',
            color: isAktif ? AppColors.success : AppColors.error,
          ),

          const SizedBox(height: 24),

          // Info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  InfoRow(
                    icon: Icons.verified_user_outlined,
                    label: 'Role',
                    value: role,
                  ),
                  InfoRow(
                    icon: Icons.badge_outlined,
                    label: 'NIP',
                    value: nip == 'null' || nip.isEmpty ? '-' : nip,
                  ),
                  InfoRow(
                    icon: Icons.work_outline_rounded,
                    label: 'Jabatan',
                    value: jabatan == 'null' || jabatan.isEmpty ? '-' : jabatan,
                  ),
                  InfoRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Terdaftar',
                    value: tanggal,
                    isLast: true,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.border),
                      foregroundColor: AppColors.textSecondary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    child: const Text('Tutup', style: AppTextStyles.bodySmall),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onUbahStatus,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: isAktif
                          ? AppColors.error
                          : AppColors.success,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    child: Text(
                      isAktif ? 'Nonaktifkan' : 'Aktifkan',
                      style: AppTextStyles.button,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
