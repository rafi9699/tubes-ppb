import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:streammatch/data/models/models.dart';
import 'package:streammatch/core/theme/app_theme.dart';
import 'package:streammatch/core/config/app_constants.dart';

class AdminMovieFormScreen extends StatefulWidget {
  final Movie? movie;
  const AdminMovieFormScreen({super.key, this.movie});
  @override
  State<AdminMovieFormScreen> createState() => _AdminMovieFormScreenState();
}

class _AdminMovieFormScreenState extends State<AdminMovieFormScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _titleCtrl   = TextEditingController();
  final _genreCtrl   = TextEditingController();
  final _descCtrl    = TextEditingController();
  final _ratingCtrl  = TextEditingController();
  final _yearCtrl    = TextEditingController();
  final _durCtrl     = TextEditingController();
  final _tagsCtrl    = TextEditingController();

  String _platform      = 'Netflix';
  String _platformColor = '#E50914';
  String _mood          = 'Seru';
  bool   _isTrending    = false;
  bool   _loading       = false;
  File?  _posterFile;
  final  _picker = ImagePicker();

  static const _platforms = ['Netflix', 'Disney+', 'Vidio', 'Prime'];
  static const _platformColors = {
    'Netflix': '#E50914',
    'Disney+': '#113CCF',
    'Vidio':   '#00B4FF',
    'Prime':   '#00A8E1',
  };
  static const _moods = [
    'Santai', 'Seru', 'Emosional', 'Ketawa', 'Misteri', 'Inspiratif'
  ];

  bool get _isEdit => widget.movie != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final m        = widget.movie!;
      _titleCtrl.text  = m.title;
      _genreCtrl.text  = m.genre;
      _descCtrl.text   = m.description;
      _ratingCtrl.text = m.rating.toString();
      _yearCtrl.text   = m.year.toString();
      _durCtrl.text    = m.duration;
      _tagsCtrl.text   = m.tags.join(', ');
      _platform        = m.platform;
      _platformColor   = _platformColors[m.platform] ?? '#E50914';
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose(); _genreCtrl.dispose(); _descCtrl.dispose();
    _ratingCtrl.dispose(); _yearCtrl.dispose(); _durCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800, maxHeight: 1200, imageQuality: 85,
    );
    if (picked != null) setState(() => _posterFile = File(picked.path));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isEdit && _posterFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih poster film dulu!'),
          backgroundColor: AppTheme.error, behavior: SnackBarBehavior.floating));
      return;
    }

    setState(() => _loading = true);

    final storage = const FlutterSecureStorage();
    final token   = await storage.read(key: AppConstants.keyToken);
    final tags    = _tagsCtrl.text.split(',').map((t) => t.trim()).toList();
    final url     = _isEdit
        ? '${AppConstants.baseUrl}/admin/movies/${widget.movie!.id}'
        : '${AppConstants.baseUrl}/admin/movies';

    final request = http.MultipartRequest('POST', Uri.parse(url));
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['title']          = _titleCtrl.text.trim();
    request.fields['genre']          = _genreCtrl.text.trim();
    request.fields['platform']       = _platform;
    request.fields['platform_color'] = _platformColor;
    request.fields['rating']         = _ratingCtrl.text.trim();
    request.fields['year']           = _yearCtrl.text.trim();
    request.fields['duration']       = _durCtrl.text.trim();
    request.fields['description']    = _descCtrl.text.trim();
    request.fields['tags']           = '["${tags.join('","')}"]';
    request.fields['mood']           = _mood;
    request.fields['is_trending']    = _isTrending ? '1' : '0';

    if (_posterFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('poster', _posterFile!.path));
    }

    try {
      final streamed = await request.send();
      final res      = await http.Response.fromStream(streamed);

      if (!mounted) return;
      setState(() => _loading = false);

      if (res.statusCode == 200 || res.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_isEdit ? 'Film berhasil diupdate!' : 'Film berhasil ditambahkan!'),
          backgroundColor: AppTheme.accentGreen,
          behavior: SnackBarBehavior.floating));
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Gagal: ${res.body}'),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating));
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: $e'),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Film' : 'Tambah Film')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: double.infinity, height: 200,
                  decoration: BoxDecoration(
                    color: AppTheme.bgSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _posterFile != null ? AppTheme.accent : AppTheme.border,
                      width: _posterFile != null ? 1.5 : 0.5,
                    ),
                  ),
                  child: _posterFile != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.file(_posterFile!, fit: BoxFit.cover))
                      : _isEdit
                          ? Stack(fit: StackFit.expand, children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.network(widget.movie!.posterUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const SizedBox())),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.black45,
                                  borderRadius: BorderRadius.circular(14)),
                                child: const Center(child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.edit_rounded, color: Colors.white, size: 32),
                                    SizedBox(height: 8),
                                    Text('Tap untuk ganti poster',
                                      style: TextStyle(color: Colors.white, fontSize: 13)),
                                  ],
                                )),
                              ),
                            ])
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_photo_alternate_rounded,
                                  color: AppTheme.textMuted, size: 48),
                                SizedBox(height: 8),
                                Text('Tap untuk pilih poster',
                                  style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                              ],
                            ),
                ),
              ),
              const SizedBox(height: 20),

              _field('Judul Film',  _titleCtrl,  'contoh: Squid Game S2'),
              _field('Genre',       _genreCtrl,  'contoh: Thriller Â· Drama'),
              _field('Deskripsi',   _descCtrl,   'Sinopsis singkat...', maxLines: 3),
              _field('Rating',      _ratingCtrl, 'contoh: 8.5', keyboardType: TextInputType.number),
              _field('Tahun',       _yearCtrl,   'contoh: 2024',  keyboardType: TextInputType.number),
              _field('Durasi',      _durCtrl,    'contoh: 2j 30m atau 10 Eps'),
              _field('Tags',        _tagsCtrl,   'contoh: Seru, Tegang, Gelap'),

              _label('Platform'),
              const SizedBox(height: 8),
              _dropdown(_platforms, _platform, (v) => setState(() {
                _platform = v!;
                _platformColor = _platformColors[v] ?? '#E50914';
              })),
              const SizedBox(height: 16),

              _label('Mood'),
              const SizedBox(height: 8),
              _dropdown(_moods, _mood, (v) => setState(() => _mood = v!)),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.bgSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.border, width: 0.5),
                ),
                child: Row(children: [
                  const Icon(Icons.trending_up_rounded,
                    color: AppTheme.textSecondary, size: 20),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('Tampilkan di Trending',
                    style: TextStyle(color: AppTheme.textPrimary, fontSize: 14))),
                  Switch(
                    value: _isTrending,
                    onChanged: (v) => setState(() => _isTrending = v),
                    activeColor: AppTheme.accent,
                    inactiveThumbColor: AppTheme.textMuted,
                    inactiveTrackColor: AppTheme.bgCard,
                    trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
                  ),
                ]),
              ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(_isEdit ? 'Simpan Perubahan' : 'Tambah Film',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dropdown(List<String> items, String value, void Function(String?) onChanged) =>
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: AppTheme.bgCard,
          isExpanded: true,
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15),
          items: items.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: onChanged,
        ),
      ),
    );

  Widget _field(String label, TextEditingController ctrl, String hint,
      {TextInputType? keyboardType, int maxLines = 1}) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _label(label),
      const SizedBox(height: 8),
      TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15),
        decoration: InputDecoration(hintText: hint),
        validator: (v) => (v == null || v.isEmpty) ? '$label wajib diisi' : null,
      ),
      const SizedBox(height: 16),
    ]);

  Widget _label(String text) => Text(text,
    style: const TextStyle(
      color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w500));
}
