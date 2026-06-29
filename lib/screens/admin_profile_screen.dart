import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../services/navigation_service.dart';
import 'notifikasi_screen.dart';
import 'pengaturan_screen.dart';
import 'role_selector_screen.dart';
import 'admin_pegawai_screen.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  bool _notifPersetujuan = true;
  bool _notifAset = true;
  bool _notifSistem = true;
  bool _biometrik = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── AppBar ────────────────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.primaryDark,
            automaticallyImplyLeading: false,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white, size: 20),
              onPressed: () => NavigationService.goHomeAdmin?.call(),
            ),
            title: const Text(
              'Profil Admin',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined,
                    color: Colors.white, size: 22),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotifikasiScreen()),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined,
                    color: Colors.white, size: 22),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PengaturanScreen()),
                ),
              ),
            ],
          ),

          // ── Profile Header Card ─────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF0D2260),
                    Color(0xFF1D4ED8),
                    Color(0xFF1E40AF),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  // Decorative circles
                  Positioned(
                    right: -20,
                    top: -20,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.04),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -10,
                    bottom: -15,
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    child: Row(
                      children: [
                        // Premium Avatar
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.35),
                                width: 2.5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.20),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.admin_panel_settings_rounded,
                            color: Colors.white,
                            size: 34,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Admin Sistem',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFB020).withValues(alpha: 0.2),
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.full),
                                  border: Border.all(
                                      color: const Color(0xFFFFB020)
                                          .withValues(alpha: 0.4)),
                                ),
                                child: const Text(
                                  'ADMINISTRATOR',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFFFB020),
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.business_outlined,
                                    size: 12,
                                    color: Colors.white.withValues(alpha: 0.55),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Biro Umum Setda Prov. Lampung',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      color: Colors.white.withValues(alpha: 0.65),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Content ───────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Informasi akun
                Text('Informasi Akun', style: AppTextStyles.overline),
                const SizedBox(height: 8),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _MenuRow(
                        icon: Icons.person_outline_rounded,
                        label: 'Username',
                        trailing: Text('admin',
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.textTertiary)),
                        onTap: () {},
                        showChevron: false,
                      ),
                      const Divider(height: 1, color: AppColors.divider, indent: 48),
                      _MenuRow(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        trailing: Text('admin@biroumum.go.id',
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.textTertiary)),
                        onTap: () {},
                        showChevron: false,
                      ),
                      const Divider(height: 1, color: AppColors.divider, indent: 48),
                      _MenuRow(
                        icon: Icons.business_outlined,
                        label: 'Unit',
                        trailing: Text('Biro Umum Setda',
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.textTertiary)),
                        onTap: () {},
                        showChevron: false,
                      ),
                      const Divider(height: 1, color: AppColors.divider, indent: 48),
                      _MenuRow(
                        icon: Icons.access_time_rounded,
                        label: 'Login Terakhir',
                        trailing: Text('08 Apr 2026 • 08:45',
                            style: AppTextStyles.caption),
                        onTap: () {},
                        showChevron: false,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Notifikasi
                Text('Notifikasi', style: AppTextStyles.overline),
                const SizedBox(height: 8),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _SwitchRow(
                        label: 'Persetujuan Baru',
                        subtitle: 'Notif saat ada permintaan masuk',
                        value: _notifPersetujuan,
                        onChanged: (v) => setState(() => _notifPersetujuan = v),
                      ),
                      const Divider(height: 1, color: AppColors.divider, indent: 16),
                      _SwitchRow(
                        label: 'Laporan Aset',
                        subtitle: 'Notif aset bermasalah atau jatuh tempo',
                        value: _notifAset,
                        onChanged: (v) => setState(() => _notifAset = v),
                      ),
                      const Divider(height: 1, color: AppColors.divider, indent: 16),
                      _SwitchRow(
                        label: 'Notifikasi Sistem',
                        subtitle: 'Update & maintenance sistem',
                        value: _notifSistem,
                        onChanged: (v) => setState(() => _notifSistem = v),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Keamanan
                Text('Keamanan', style: AppTextStyles.overline),
                const SizedBox(height: 8),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _SwitchRow(
                        label: 'Autentikasi Biometrik',
                        subtitle: 'Gunakan sidik jari untuk login',
                        value: _biometrik,
                        onChanged: (v) => setState(() => _biometrik = v),
                      ),
                      const Divider(height: 1, color: AppColors.divider, indent: 16),
                      _MenuRow(
                        icon: Icons.lock_reset_rounded,
                        label: 'Ganti Password',
                        onTap: () => _showChangePasswordDialog(context),
                      ),
                      const Divider(height: 1, color: AppColors.divider, indent: 48),
                      _MenuRow(
                        icon: Icons.history_rounded,
                        label: 'Riwayat Login',
                        onTap: () => _showLoginHistoryDialog(context),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Manajemen
                Text('Manajemen', style: AppTextStyles.overline),
                const SizedBox(height: 8),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _MenuRow(
                        icon: Icons.group_outlined,
                        label: 'Kelola Pegawai',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AdminPegawaiScreen()),
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.divider, indent: 48),
                      _MenuRow(
                        icon: Icons.backup_outlined,
                        label: 'Backup Data',
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Backup berhasil dijadwalkan')),
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.divider, indent: 48),
                      _MenuRow(
                        icon: Icons.info_outline_rounded,
                        label: 'Versi Aplikasi',
                        trailing: Text('v1.0.0', style: AppTextStyles.caption),
                        onTap: () => _showAboutDialog(context),
                        showChevron: false,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Logout — professional destructive button
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.errorSurface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.30)),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      onTap: () => _showLogoutDialog(context),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.logout_rounded,
                            size: 18,
                            color: AppColors.error,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Keluar dari Akun',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _showLoginHistoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Riwayat Login', style: AppTextStyles.h3),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text('• Hari ini, 08:30 — Android (emulator)'),
            SizedBox(height: 6),
            Text('• Kemarin, 17:45 — Android'),
            SizedBox(height: 6),
            Text('• 2 hari lalu, 09:12 — Android'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Tentang Aplikasi', style: AppTextStyles.h3),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.account_balance_rounded, size: 48, color: AppColors.primary),
            SizedBox(height: 12),
            Text('SIGEDARA LAMPUNG', style: AppTextStyles.h2, textAlign: TextAlign.center),
            SizedBox(height: 4),
            Text('Versi 1.0.0', textAlign: TextAlign.center),
            SizedBox(height: 8),
            Text('Sistem Manajemen Aset & Peminjaman\nKantor Biro Umum',
                textAlign: TextAlign.center, style: AppTextStyles.bodySmall),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Ganti Password', style: AppTextStyles.h3),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PassField(label: 'Password Lama', controller: oldCtrl),
            const SizedBox(height: 12),
            _PassField(label: 'Password Baru', controller: newCtrl),
            const SizedBox(height: 12),
            _PassField(label: 'Konfirmasi Password Baru', controller: confirmCtrl),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Simpan', style: AppTextStyles.button),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final navigator = Navigator.of(context, rootNavigator: true);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar', style: AppTextStyles.h3),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari panel admin?',
          style: AppTextStyles.bodySmall,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              navigator.pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const RoleSelectorScreen()),
                (_) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Keluar', style: AppTextStyles.button),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool showChevron;

  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: AppTextStyles.body)),
            if (trailing != null) trailing!,
            if (showChevron && trailing == null)
              const Icon(Icons.chevron_right_rounded,
                  size: 18, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.h4),
                const SizedBox(height: 1),
                Text(subtitle, style: AppTextStyles.caption),
              ],
            ),
          ),
          Switch.adaptive(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _PassField extends StatefulWidget {
  final String label;
  final TextEditingController controller;

  const _PassField({required this.label, required this.controller});

  @override
  State<_PassField> createState() => _PassFieldState();
}

class _PassFieldState extends State<_PassField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppTextStyles.label),
        const SizedBox(height: 6),
        TextField(
          controller: widget.controller,
          obscureText: _obscure,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            suffixIcon: IconButton(
              icon: Icon(
                _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 18,
                color: AppColors.textSecondary,
              ),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
        ),
      ],
    );
  }
}