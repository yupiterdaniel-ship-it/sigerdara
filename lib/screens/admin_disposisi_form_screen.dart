import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../services/database_service.dart';

class AdminDisposisiFormScreen extends StatefulWidget {
  const AdminDisposisiFormScreen({super.key});

  @override
  State<AdminDisposisiFormScreen> createState() =>
      _AdminDisposisiFormScreenState();
}

class _AdminDisposisiFormScreenState extends State<AdminDisposisiFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomorCtrl = TextEditingController();
  final _perihalCtrl = TextEditingController();
  final _dariCtrl = TextEditingController();
  final _kepadaCtrl = TextEditingController();
  final _instruksiCtrl = TextEditingController();

  DateTime _tanggalSurat = DateTime.now();
  String _urgensi = 'biasa';
  XFile? _fotoFile;
  Uint8List? _fotoBytes;
  bool _saving = false;

  static const List<Map<String, dynamic>> _urgensiOptions = [
    {'value': 'biasa', 'label': 'Biasa'},
    {'value': 'segera', 'label': 'Segera'},
    {'value': 'sangat_segera', 'label': 'Sangat Segera'},
  ];

  Color _urgensiColor(String val) {
    if (val == 'segera') return AppColors.warning;
    if (val == 'sangat_segera') return AppColors.error;
    return AppColors.textHint;
  }

  IconData _urgensiIcon(String val) {
    if (val == 'sangat_segera') return Icons.warning_amber_rounded;
    if (val == 'segera') return Icons.watch_later_rounded;
    return Icons.remove_circle_outline_rounded;
  }

  @override
  void dispose() {
    _nomorCtrl.dispose();
    _perihalCtrl.dispose();
    _dariCtrl.dispose();
    _kepadaCtrl.dispose();
    _instruksiCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggalSurat,
      firstDate: DateTime(2000),
      lastDate: DateTime(2099),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _tanggalSurat = picked);
  }

  Future<void> _pilihFoto() async {
    final action = await showModalBottomSheet<String>(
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
              'Sumber Foto Surat',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.camera_alt_rounded,
                    color: AppColors.primary, size: 20),
              ),
              title: const Text('Kamera', style: TextStyle(fontFamily: 'Inter')),
              subtitle: const Text('Foto surat secara langsung',
                  style: TextStyle(fontSize: 12)),
              onTap: () => Navigator.pop(context, 'kamera'),
            ),
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.photo_library_rounded,
                    color: AppColors.info, size: 20),
              ),
              title: const Text('Galeri', style: TextStyle(fontFamily: 'Inter')),
              subtitle: const Text('Pilih dari foto yang tersimpan',
                  style: TextStyle(fontSize: 12)),
              onTap: () => Navigator.pop(context, 'galeri'),
            ),
            if (_fotoFile != null)
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.error, size: 20),
                ),
                title: const Text('Hapus Foto',
                    style: TextStyle(
                        fontFamily: 'Inter', color: AppColors.error)),
                onTap: () => Navigator.pop(context, 'hapus'),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );

    if (action == 'hapus') {
      setState(() {
        _fotoFile = null;
        _fotoBytes = null;
      });
      return;
    }
    if (action == null) return;

    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: action == 'kamera' ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );

    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() {
        _fotoFile = file;
        _fotoBytes = bytes;
      });
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      String? fotoUrl;
      if (_fotoFile != null && _fotoBytes != null) {
        fotoUrl = await DatabaseService.uploadFotoSurat(
          _fotoFile!.path,
          _fotoBytes!,
        );
      }

      final tanggalStr =
          '${_tanggalSurat.year}-${_tanggalSurat.month.toString().padLeft(2, '0')}-${_tanggalSurat.day.toString().padLeft(2, '0')}';

      await DatabaseService.tambahDisposisi(
        nomorSurat: _nomorCtrl.text.trim(),
        tanggalSurat: tanggalStr,
        perihal: _perihalCtrl.text.trim(),
        dari: _dariCtrl.text.trim(),
        kepada: _kepadaCtrl.text.trim(),
        instruksi: _instruksiCtrl.text.trim().isEmpty
            ? null
            : _instruksiCtrl.text.trim(),
        urgensi: _urgensi,
        fotoSuratUrl: fotoUrl,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Disposisi surat berhasil disimpan!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _formatTanggal(DateTime dt) {
    const bulan = [
      '',
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    return '${dt.day} ${bulan[dt.month]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        title: const Text(
          'Disposisi Surat Baru',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
          children: [
            // ── Foto Surat ─────────────────────────────────────────────────
            _SectionTitle(title: 'Foto Surat', icon: Icons.image_rounded),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _pilihFoto,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: _fotoBytes != null ? 220 : 130,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _fotoBytes != null
                        ? AppColors.primary
                        : AppColors.divider,
                    width: _fotoBytes != null ? 2 : 1.5,
                  ),
                ),
                child: _fotoBytes != null
                    ? Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.memory(
                              _fotoBytes!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap: () => setState(() {
                                _fotoFile = null;
                                _fotoBytes = null;
                              }),
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.edit_rounded,
                                      size: 12, color: Colors.white),
                                  SizedBox(width: 4),
                                  Text(
                                    'Ganti Foto',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white,
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: AppColors.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Scan / Upload Foto Surat',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Ketuk untuk memilih dari kamera atau galeri',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              color: AppColors.textHint,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Data Surat ─────────────────────────────────────────────────
            const _SectionTitle(
                title: 'Data Surat', icon: Icons.description_rounded),
            const SizedBox(height: 12),

            _buildField(
              controller: _nomorCtrl,
              label: 'Nomor Surat',
              hint: 'Contoh: 001/BIRO/VI/2026',
              icon: Icons.tag_rounded,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Nomor surat wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),

            // Tanggal Surat
            GestureDetector(
              onTap: _pilihTanggal,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 20, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tanggal Surat',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatTanggal(_tanggalSurat),
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Icon(Icons.edit_calendar_rounded,
                        size: 18, color: AppColors.textHint),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            _buildField(
              controller: _perihalCtrl,
              label: 'Perihal / Subjek',
              hint: 'Contoh: Undangan Rapat Koordinasi',
              icon: Icons.subject_rounded,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Perihal wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),

            _buildField(
              controller: _dariCtrl,
              label: 'Dari (Pengirim)',
              hint: 'Contoh: Kepala Biro Umum',
              icon: Icons.person_rounded,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Pengirim wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),

            _buildField(
              controller: _kepadaCtrl,
              label: 'Kepada (Penerima Disposisi)',
              hint: 'Contoh: Kabag Perlengkapan',
              icon: Icons.person_pin_rounded,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Penerima wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),

            _buildField(
              controller: _instruksiCtrl,
              label: 'Instruksi Disposisi (Opsional)',
              hint: 'Contoh: Mohon ditindaklanjuti sesuai prosedur',
              icon: Icons.assignment_outlined,
              maxLines: 3,
            ),

            const SizedBox(height: 24),

            // ── Urgensi ────────────────────────────────────────────────────
            const _SectionTitle(
                title: 'Tingkat Urgensi',
                icon: Icons.priority_high_rounded),
            const SizedBox(height: 12),

            Row(
              children: List.generate(_urgensiOptions.length, (index) {
                final opt = _urgensiOptions[index];
                final val = opt['value'] as String;
                final label = opt['label'] as String;
                final color = _urgensiColor(val);
                final isSelected = _urgensi == val;
                final isLast = index == _urgensiOptions.length - 1;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _urgensi = val),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: EdgeInsets.only(right: isLast ? 0 : 8),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color.withValues(alpha: 0.12)
                            : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? color : AppColors.divider,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            _urgensiIcon(val),
                            color: isSelected ? color : AppColors.textHint,
                            size: 20,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            label,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: isSelected
                                  ? color
                                  : AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 32),

            // ── Simpan Button ──────────────────────────────────────────────
            GradientButton(
              label: 'Simpan Disposisi',
              icon: Icons.save_rounded,
              isLoading: _saving,
              onPressed: _simpan,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: AppColors.primary),
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }
}

// ── Section Title ─────────────────────────────────────────────────────────────
class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
