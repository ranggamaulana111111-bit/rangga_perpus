import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import '../models/book.dart';
import '../theme/app_colors.dart';
import 'book_reader_screen.dart';

class PdfReaderScreen extends StatefulWidget {
  final Book book;

  const PdfReaderScreen({super.key, required this.book});

  @override
  State<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends State<PdfReaderScreen> {
  String? _localPath;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  Future<void> _prepare() async {
    final fp = widget.book.filePath;
    if (fp == null || fp.isEmpty) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BookReaderScreen(book: widget.book),
          ),
        );
      }
      return;
    }

    try {
      if (kIsWeb) {
        _error = 'PDF reader tidak didukung di web';
        return;
      }
      if (fp.startsWith('assets/')) {
        final dir = await getTemporaryDirectory();
        final fileName = fp.split('/').last;
        _localPath = '${dir.path}/$fileName';
      } else if (fp.startsWith('http')) {
        _error = 'PDF dari URL belum didukung';
      } else if (await File(fp).exists()) {
        _localPath = fp;
      } else {
        _error = 'File tidak ditemukan';
      }
    } catch (e) {
      _error = 'Gagal membuka PDF: $e';
    }

    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book.title, style: const TextStyle(fontSize: 16)),
        centerTitle: true,
      ),
      body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline_rounded,
                            size: 48, color: AppColors.error.withAlpha(150)),
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    BookReaderScreen(book: widget.book),
                              ),
                            );
                          },
                          child: const Text('Baca Teks'),
                        ),
                      ],
                    ),
                  )
                : PDFView(
                    filePath: _localPath!,
                    enableSwipe: true,
                    swipeHorizontal: false,
                    autoSpacing: true,
                    pageFling: true,
                    onRender: (_) {},
                    onError: (e) {
                      if (mounted) {
                        setState(() => _error = 'Gagal render PDF: $e');
                      }
                    },
                  ),
    );
  }
}
