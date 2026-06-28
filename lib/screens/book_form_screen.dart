import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../database/database_helper.dart';
import '../models/book.dart';
import '../theme/app_colors.dart';
import 'barcode_scanner_screen.dart';

class BookFormScreen extends StatefulWidget {
  final Book? book;

  const BookFormScreen({super.key, this.book});

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _descController = TextEditingController();
  final _contentController = TextEditingController();
  final _pageController = TextEditingController();
  final _imageUrlController = TextEditingController();
  String? _localImagePath;

  String _selectedCategory = 'Fiksi';
  String _selectedStatus = 'Belum Dibaca';
  DateTime _selectedDate = DateTime.now();
  bool _loading = false;

  bool get _isEditing => widget.book != null;

  final List<String> _categories = [
    'Fiksi',
    'Non-Fiksi',
    'Fiksi Sejarah',
    'Pengembangan Diri',
    'Sains',
    'Teknologi',
  ];

  final List<String> _statuses = [
    'Belum Dibaca',
    'Sedang Dibaca',
    'Sudah Dibaca',
  ];

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final b = widget.book!;
      _titleController.text = b.title;
      _authorController.text = b.author;
      _descController.text = b.description;
      _contentController.text = b.content ?? '';
      _pageController.text = b.pageCount.toString();
      _selectedCategory = b.category;
      _selectedStatus = b.status;
      _selectedDate = b.createdAt != null
          ? DateTime.tryParse(b.createdAt!) ?? DateTime.now()
          : DateTime.now();
      _imageUrlController.text = b.coverImageUrl ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _descController.dispose();
    _contentController.dispose();
    _pageController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primary,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, maxWidth: 600);
    if (picked != null) {
      setState(() => _localImagePath = picked.path);
    }
  }

  void _showImagePickerSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Pilih Gambar Sampul',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              dense: true,
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.photo_library_rounded,
                    color: AppColors.primary, size: 18),
              ),
              title: const Text('Galeri',
                  style: TextStyle(color: Colors.white, fontSize: 13)),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              dense: true,
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.camera_alt_rounded,
                    color: AppColors.primary, size: 18),
              ),
              title: const Text('Kamera',
                  style: TextStyle(color: Colors.white, fontSize: 13)),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
            if (_localImagePath != null) ...[
              Divider(color: AppColors.glassBorder, height: 1),
              ListTile(
                dense: true,
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.error.withAlpha(20),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(Icons.delete_rounded,
                      color: AppColors.error, size: 18),
                ),
                title: const Text('Hapus gambar',
                    style: TextStyle(color: AppColors.error, fontSize: 13)),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _localImagePath = null);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          _localImagePath != null
              ? Icons.image_rounded
              : Icons.add_photo_alternate_rounded,
          size: 32,
          color: AppColors.textMuted,
        ),
        const SizedBox(height: 6),
        Text(
          _localImagePath != null
              ? 'Ganti gambar'
              : 'Ketuk untuk menambahkan gambar',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final book = Book(
      id: widget.book?.id,
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      description: _descController.text.trim(),
      content: _contentController.text.trim().isEmpty
          ? null
          : _contentController.text.trim(),
      category: _selectedCategory,
      year: _selectedDate.year,
      pageCount: int.parse(_pageController.text.trim()),
      status: _selectedStatus,
      coverImageUrl: _localImagePath ??
          (_imageUrlController.text.trim().isEmpty
              ? null
              : _imageUrlController.text.trim()),
      createdAt: _isEditing
          ? widget.book!.createdAt
          : DateTime.now().toIso8601String(),
    );

    try {
      final db = DatabaseHelper.instance;
      if (_isEditing) {
        await db.updateBook(book);
      } else {
        await db.insertBook(book);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      AppColors.showError(context, 'Gagal menyimpan: $e');
      return;
    }

    if (!mounted) return;
    setState(() => _loading = false);
    AppColors.showSuccess(
        context, _isEditing ? 'Buku berhasil diperbarui' : 'Buku berhasil ditambahkan');
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'EDIT BUKU' : 'TAMBAH BUKU'),
      ),
      body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _glassInput(
                  controller: _titleController,
                  label: 'Judul Buku',
                  hint: 'Masukkan judul buku',
                  icon: Icons.title_rounded,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Judul tidak boleh kosong' : null,
                ),
                const SizedBox(height: 14),
                _glassInput(
                  controller: _authorController,
                  label: 'Penulis',
                  hint: 'Masukkan nama penulis',
                  icon: Icons.person_outline_rounded,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Penulis tidak boleh kosong' : null,
                ),
                const SizedBox(height: 14),
                _glassInput(
                  controller: _descController,
                  label: 'Deskripsi',
                  hint: 'Masukkan deskripsi buku',
                  icon: Icons.description_outlined,
                  maxLines: 4,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Deskripsi tidak boleh kosong' : null,
                ),
                const SizedBox(height: 14),

                // Content
                _fieldLabel('Konten Buku'),
                const SizedBox(height: 6),
                _glassInput(
                  controller: _contentController,
                  label: '',
                  hint: 'Masukkan teks/isi buku di sini...',
                  icon: Icons.article_outlined,
                  maxLines: 8,
                  validator: null,
                  noLabel: true,
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final result = await Navigator.push<String>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BarcodeScannerScreen(),
                        ),
                      );
                      if (result != null && mounted) {
                        AppColors.showSuccess(context, 'ISBN: $result');
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: BorderSide(color: AppColors.primary.withAlpha(60)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
                    label: const Text(
                      'Scan ISBN Barcode',
                      style: TextStyle(fontSize: 12, letterSpacing: 0.5),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Cover image
                _fieldLabel('Gambar Sampul'),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: _showImagePickerSheet,
                  child: Container(
                    width: double.infinity,
                    height: 140,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: AppColors.glassBg,
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: _localImagePath != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: kIsWeb
                                ? Image.network(
                                    _localImagePath!,
                                    width: double.infinity,
                                    height: 140,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        _imagePlaceholder(),
                                  )
                                : Image.file(
                                    File(_localImagePath!),
                                    width: double.infinity,
                                    height: 140,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        _imagePlaceholder(),
                                  ),
                          )
                        : _imagePlaceholder(),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Atau masukkan URL gambar',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 6),
                _glassInput(
                  controller: _imageUrlController,
                  label: '',
                  hint: 'https://covers.openlibrary.org/b/id/...',
                  icon: Icons.image_outlined,
                  validator: null,
                  noLabel: true,
                ),
                const SizedBox(height: 14),

                // Category
                _fieldLabel('Kategori'),
                const SizedBox(height: 6),
                _glassDropdown(
                  value: _selectedCategory,
                  items: _categories,
                  icon: Icons.category_rounded,
                  onChanged: (v) => setState(() => _selectedCategory = v),
                ),
                const SizedBox(height: 14),

                // Status
                _fieldLabel('Status Baca'),
                const SizedBox(height: 8),
                Row(
                  children: _statuses.map((s) {
                    final selected = _selectedStatus == s;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedStatus = s),
                        child: Container(
                          margin: EdgeInsets.only(
                            right: s != _statuses.last ? 6 : 0,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: selected
                                ? AppColors.statusColor(s).withAlpha(25)
                                : AppColors.glassBg,
                            border: Border.all(
                              color: selected
                                  ? AppColors.statusColor(s)
                                  : AppColors.glassBorder,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                AppColors.statusIcon(s),
                                size: 16,
                                color: selected
                                    ? AppColors.statusColor(s)
                                    : AppColors.textMuted,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                s,
                                style: TextStyle(
                                  fontSize: 9,
                                  color: selected
                                      ? AppColors.statusColor(s)
                                      : AppColors.textMuted,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // Date
                _fieldLabel('Tanggal Ditambahkan'),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: AppColors.glassBg,
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today_rounded,
                            color: AppColors.primary, size: 18),
                        const SizedBox(width: 10),
                        Text(
                          DateFormat('dd MMMM yyyy', 'id')
                              .format(_selectedDate),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                          ),
                        ),
                        const Spacer(),
                        Icon(Icons.arrow_drop_down_rounded,
                            color: AppColors.textMuted),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _glassInput(
                  controller: _pageController,
                  label: 'Jumlah Halaman',
                  hint: 'Masukkan jumlah halaman',
                  icon: Icons.numbers_rounded,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Tidak boleh kosong';
                    if (int.tryParse(v.trim()) == null) return 'Masukkan angka';
                    return null;
                  },
                ),
                const SizedBox(height: 28),

                // Save button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      elevation: 0,
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isEditing ? 'PERBARUI BUKU' : 'SIMPAN BUKU',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        color: AppColors.textMuted,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1,
      ),
    );
  }

  Widget _glassInput({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool noLabel = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!noLabel) _fieldLabel(label),
        if (!noLabel) const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            color: AppColors.glassBg,
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: TextFormField(
            controller: controller,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
            ),
            maxLines: maxLines,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
              prefixIcon: Icon(icon, color: AppColors.primary, size: 18),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator: validator,
          ),
        ),
      ],
    );
  }

  Widget _glassDropdown({
    required String value,
    required List<String> items,
    required IconData icon,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: AppColors.glassBg,
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        dropdownColor: AppColors.surface,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13,
        ),
        items: items.map((c) {
          return DropdownMenuItem(
            value: c,
            child: Text(c),
          );
        }).toList(),
        onChanged: (v) => onChanged(v!),
        decoration: InputDecoration(
          border: InputBorder.none,
          prefixIcon:
              Icon(icon, color: AppColors.primary, size: 18),
        ),
      ),
    );
  }
}
