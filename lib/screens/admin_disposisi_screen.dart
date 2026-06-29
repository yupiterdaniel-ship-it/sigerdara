import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../services/database_service.dart';
import 'admin_disposisi_form_screen.dart';

class AdminDisposisiScreen extends StatefulWidget {
  const AdminDisposisiScreen({super.key});

  @override
  State<AdminDisposisiScreen> createState() => _AdminDisposisiScreenState();
}

class _AdminDisposisiScreenState extends State<AdminDisposisiScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _semua = [];
  bool _loading = true;
  String _error = '';
  bool _tableNotFound = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
      _tableNotFound = false;
    });
    try {
      final data = await DatabaseService.getDisposisiSurat();
      if (mounted) setState(() => _semua = data);
    } catch (e) {
      final errStr = e.toString().toLowerCase();
      // Deteksi error karena tabel belum dibuat di Supabase
      final isTabelBelumAda = errStr.contains('relation') ||
          errStr.contains('does not exist') ||
          errStr.contains('42p01') ||
          errStr.contains('undefined table') ||
          errStr.contains('disposisi_surat');
      if (mounted) {
        setState(() {
          _tableNotFound = isTabelBelumAda;
          _error = isTabelBelumAda ? '' : e.toString();
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> _filterByStatus(String? status) {
    if (status == null) return _semua;
    return _semua.where((d) => d['status'] == status).toList();
  }

  Future<void> _updateStatus(String id, String currentStatus) async {
    final options = <String>['baru', 'diproses', 'selesai'];
    final labels = {'baru': 'Baru', 'diproses': 'Diproses', 'selesai': 'Selesai'};
    final colors = {
      'baru': AppColors.info,
      'diproses': AppColors.warning,
      'selesai': AppColors.success,
    };

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Ubah Status Disposisi',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ...options.map((s) {
              final isActive = s == currentStatus;
              return ListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colors[s]!.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    s == 'baru'
                        ? Icons.fiber_new_rounded
                        : s == 'diproses'
                            ? Icons.autorenew_rounded
                            : Icons.check_circle_rounded,
                    color: colors[s],
                    size: 18,
                  ),
                ),
                title: Text(
                  labels[s]!,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: isActive ? colors[s] : AppColors.textPrimary,
                  ),
                ),
                trailing: isActive
                    ? Icon(Icons.check_rounded, color: colors[s])
                    : null,
                onTap: () async {
                  Navigator.pop(context);
                  if (isActive) return;
                  try {
                    await DatabaseService.updateStatusDisposisi(
                      disposisiId: id,
                      status: s,
                    );
                    await _load();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Status diubah ke ${labels[s]}'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Gagal: $e'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  }
                },
              );
            }),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _hapus(String id, String perihal) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hapus Disposisi',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
        content: Text('Hapus disposisi "$perihal"? Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;
    try {
      await DatabaseService.hapusDisposisi(id);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Disposisi berhasil dihapus'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            floating: false,
            backgroundColor: AppColors.primaryDark,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                onPressed: _load,
                tooltip: 'Refresh',
              ),
              const SizedBox(width: 4),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: _DisposisiHeader(),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                color: AppColors.primaryDark,
                child: TabBar(
                  controller: _tabController,
                  isScrollable: false,
                  indicatorColor: AppColors.gold,
                  indicatorWeight: 3,
                  labelPadding: EdgeInsets.zero,
                  tabs: [
                    _tab('Semua', null),
                    _tab('Baru', AppColors.info),
                    _tab('Diproses', AppColors.warning),
                    _tab('Selesai', AppColors.success),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : _tableNotFound
                ? _BelumAktifView(onRefresh: _load)
                : _error.isNotEmpty
                    ? EmptyState(
                        icon: Icons.error_outline_rounded,
                        title: 'Gagal memuat data',
                        subtitle: _error,
                        actionLabel: 'Coba Lagi',
                        onAction: _load,
                      )
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _DisposisiList(
                        items: _filterByStatus(null),
                        onRefresh: _load,
                        onUpdateStatus: _updateStatus,
                        onHapus: _hapus,
                      ),
                      _DisposisiList(
                        items: _filterByStatus('baru'),
                        onRefresh: _load,
                        onUpdateStatus: _updateStatus,
                        onHapus: _hapus,
                      ),
                      _DisposisiList(
                        items: _filterByStatus('diproses'),
                        onRefresh: _load,
                        onUpdateStatus: _updateStatus,
                        onHapus: _hapus,
                      ),
                      _DisposisiList(
                        items: _filterByStatus('selesai'),
                        onRefresh: _load,
                        onUpdateStatus: _updateStatus,
                        onHapus: _hapus,
                      ),
                    ],
                  ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminDisposisiFormScreen(),
            ),
          );
          if (result == true) _load();
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Disposisi Baru',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _tab(String label, Color? color) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (color != null) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Belum Aktif View ──────────────────────────────────────────────────────────
class _BelumAktifView extends StatelessWidget {
  final VoidCallback onRefresh;
  const _BelumAktifView({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 40),
      child: Column(
        children: [
          // Icon ilustrasi
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.warning.withValues(alpha: 0.15),
                  AppColors.warning.withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              color: AppColors.warning,
              size: 46,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Fitur Belum Aktif',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tabel disposisi_surat belum dibuat\ndi database Supabase.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),

          // Card instruksi
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.info_outline_rounded,
                          color: AppColors.primary, size: 16),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Cara Mengaktifkan',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _StepItem(
                  step: '1',
                  text: 'Buka Supabase Dashboard project Anda',
                ),
                _StepItem(
                  step: '2',
                  text: 'Klik menu SQL Editor di sidebar kiri',
                ),
                _StepItem(
                  step: '3',
                  text: 'Salin SQL di bawah ini dan klik Run',
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // SQL Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const SelectableText(
              'CREATE TABLE disposisi_surat (\n'
              '  id UUID PRIMARY KEY\n'
              '    DEFAULT gen_random_uuid(),\n'
              '  nomor_surat TEXT NOT NULL,\n'
              '  tanggal_surat DATE NOT NULL,\n'
              '  perihal TEXT NOT NULL,\n'
              '  dari TEXT NOT NULL,\n'
              '  kepada TEXT NOT NULL,\n'
              '  instruksi TEXT,\n'
              "  urgensi TEXT DEFAULT 'biasa',\n"
              "  status TEXT DEFAULT 'baru',\n"
              '  foto_surat_url TEXT,\n'
              '  created_by UUID\n'
              '    REFERENCES profiles(id),\n'
              '  created_at TIMESTAMPTZ\n'
              '    DEFAULT NOW(),\n'
              '  updated_at TIMESTAMPTZ\n'
              '    DEFAULT NOW()\n'
              ');\n\n'
              'INSERT INTO storage.buckets\n'
              "  (id, name, public)\n"
              "VALUES ('surat', 'surat', true);",
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: 11,
                color: Color(0xFF7DD3FC),
                height: 1.6,
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Tombol Coba Lagi
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text(
                'Coba Lagi Setelah SQL Dijalankan',
                style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                foregroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final String step;
  final String text;
  const _StepItem({required this.step, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                step,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────
class _DisposisiHeader extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F2A5F), Color(0xFF1D4ED8), Color(0xFF0F2A5F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            bottom: 30,
            left: -30,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withValues(alpha: 0.05),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 60),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.gold,
                              AppColors.gold.withValues(alpha: 0.7),
                            ],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.gold.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.description_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Disposisi Surat',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Kelola surat masuk & disposisi',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Disposisi List ────────────────────────────────────────────────────────────
class _DisposisiList extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final VoidCallback onRefresh;
  final Future<void> Function(String id, String status) onUpdateStatus;
  final Future<void> Function(String id, String perihal) onHapus;

  const _DisposisiList({
    required this.items,
    required this.onRefresh,
    required this.onUpdateStatus,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const EmptyState(
        icon: Icons.inbox_rounded,
        title: 'Belum ada disposisi',
        subtitle: 'Tekan tombol + untuk menambah disposisi surat baru',
      );
    }
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        itemCount: items.length,
        itemBuilder: (context, i) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _DisposisiTile(
              data: items[i],
              onUpdateStatus: onUpdateStatus,
              onHapus: onHapus,
            ),
          );
        },
      ),
    );
  }
}

// ── Disposisi Tile ────────────────────────────────────────────────────────────
class _DisposisiTile extends StatelessWidget {
  final Map<String, dynamic> data;
  final Future<void> Function(String id, String status) onUpdateStatus;
  final Future<void> Function(String id, String perihal) onHapus;

  const _DisposisiTile({
    required this.data,
    required this.onUpdateStatus,
    required this.onHapus,
  });

  Color get _statusColor {
    final s = data['status'] ?? 'baru';
    return s == 'baru'
        ? AppColors.info
        : s == 'diproses'
            ? AppColors.warning
            : AppColors.success;
  }

  Color get _urgensiColor {
    final u = data['urgensi'] ?? 'biasa';
    return u == 'biasa'
        ? AppColors.textHint
        : u == 'segera'
            ? AppColors.warning
            : AppColors.error;
  }

  String get _statusLabel {
    final s = data['status'] ?? 'baru';
    return s == 'baru' ? 'Baru' : s == 'diproses' ? 'Diproses' : 'Selesai';
  }

  String get _urgensiLabel {
    final u = data['urgensi'] ?? 'biasa';
    return u == 'biasa'
        ? 'Biasa'
        : u == 'segera'
            ? 'Segera'
            : 'Sangat Segera';
  }

  String _formatTanggal(String? raw) {
    if (raw == null) return '-';
    try {
      final dt = DateTime.parse(raw);
      const bulan = [
        '',
        'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des',
      ];
      return '${dt.day} ${bulan[dt.month]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = data['id']?.toString() ?? '';
    final status = data['status']?.toString() ?? 'baru';
    final perihal = data['perihal']?.toString() ?? '-';
    final nomorSurat = data['nomor_surat']?.toString() ?? '-';
    final dari = data['dari']?.toString() ?? '-';
    final kepada = data['kepada']?.toString() ?? '-';
    final tanggal = _formatTanggal(data['tanggal_surat']?.toString());
    final instruksi = data['instruksi']?.toString();
    final fotoUrl = data['foto_surat_url']?.toString();

    return GestureDetector(
      onTap: () => _showDetail(context, fotoUrl, instruksi, kepada, dari, perihal, nomorSurat, tanggal),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _statusColor.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
            const BoxShadow(
              color: Color(0x08000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
          border: Border.all(color: _statusColor.withValues(alpha: 0.18)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // Accent stripe
                Container(width: 5, color: _statusColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header row
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                perihal,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            PopupMenuButton<String>(
                              onSelected: (v) {
                                if (v == 'status') {
                                  onUpdateStatus(id, status);
                                } else if (v == 'hapus') {
                                  onHapus(id, perihal);
                                }
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: 'status',
                                  child: Row(
                                    children: [
                                      Icon(Icons.swap_horiz_rounded, size: 18, color: AppColors.primary),
                                      SizedBox(width: 8),
                                      Text('Ubah Status'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'hapus',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                                      SizedBox(width: 8),
                                      Text('Hapus', style: TextStyle(color: AppColors.error)),
                                    ],
                                  ),
                                ),
                              ],
                              icon: const Icon(Icons.more_vert_rounded, size: 18, color: AppColors.textHint),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        // Nomor surat
                        Row(
                          children: [
                            const Icon(Icons.tag_rounded, size: 13, color: AppColors.textHint),
                            const SizedBox(width: 4),
                            Text(
                              nomorSurat,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const Spacer(),
                            const Icon(Icons.calendar_today_rounded, size: 13, color: AppColors.textHint),
                            const SizedBox(width: 4),
                            Text(
                              tanggal,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Dari → Kepada
                        Row(
                          children: [
                            const Icon(Icons.person_outline_rounded, size: 13, color: AppColors.textHint),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '$dari → $kepada',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Badges row
                        Row(
                          children: [
                            _Badge(label: _statusLabel, color: _statusColor),
                            const SizedBox(width: 6),
                            _Badge(label: _urgensiLabel, color: _urgensiColor),
                            if (fotoUrl != null) ...[
                              const SizedBox(width: 6),
                              _Badge(
                                label: 'Ada Foto',
                                color: AppColors.primary,
                                icon: Icons.image_rounded,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDetail(
    BuildContext context,
    String? fotoUrl,
    String? instruksi,
    String kepada,
    String dari,
    String perihal,
    String nomorSurat,
    String tanggal,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (ctx, ctrl) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: ctrl,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  children: [
                    Text(
                      perihal,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'No. $nomorSurat — $tanggal',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Foto surat
                    if (fotoUrl != null && fotoUrl.isNotEmpty) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          fotoUrl,
                          fit: BoxFit.cover,
                          height: 220,
                          width: double.infinity,
                          loadingBuilder: (ctx, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              height: 220,
                              color: AppColors.surfaceVariant,
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (_, __, ___) => Container(
                            height: 100,
                            color: AppColors.surfaceVariant,
                            child: const Center(
                              child: Icon(Icons.broken_image_rounded,
                                  color: AppColors.textHint, size: 40),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    _DetailRow(label: 'Dari', value: dari),
                    _DetailRow(label: 'Kepada', value: kepada),
                    if (instruksi != null && instruksi.isNotEmpty)
                      _DetailRow(label: 'Instruksi', value: instruksi),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const _Badge({required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const Text(' : ',
              style: TextStyle(color: AppColors.textHint, fontSize: 12)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
