import 'package:flutter/material.dart';

import '../models/catatan.dart';
import '../theme/app_theme.dart';

class CatatanScreen extends StatefulWidget {
  const CatatanScreen({super.key});

  @override
  State<CatatanScreen> createState() => _CatatanScreenState();
}

class _CatatanScreenState extends State<CatatanScreen>
    with SingleTickerProviderStateMixin {
  static const String _appBarTitle = 'Kelompok 1 IF-A – PANEN';

  late final TabController _tabController;
  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _nominalController = TextEditingController();

  final List<Catatan> _data = [
    Catatan(
      judul: 'Beli pupuk NPK',
      kategori: 'Pupuk & Bibit',
      nominal: 450000,
      pemasukan: false,
      foto: 'Pupuk & Nutrisi',
    ),
    Catatan(
      judul: 'Panen cabai 120 kg',
      kategori: 'Hasil Panen',
      nominal: 3600000,
      pemasukan: true,
      foto: 'Cabai & Sayur',
    ),
  ];

  String _searchQuery = '';
  int _selectedVisibleIndex = 0;
  bool _isNewMode = false;

  bool _pemasukan = true;
  String _kategori = kategoriCatatanList.first;
  String _foto = fotoCatatanList.first;
  DateTime _tanggal = DateTime.now();

  List<int> get _filteredSourceIndices {
    final query = _searchQuery.trim().toLowerCase();
    final indices = <int>[];
    for (var i = 0; i < _data.length; i++) {
      final item = _data[i];
      if (query.isEmpty ||
          item.judul.toLowerCase().contains(query) ||
          item.kategori.toLowerCase().contains(query)) {
        indices.add(i);
      }
    }
    return indices;
  }

  int get _saldo => _data.fold(
      0, (sum, c) => sum + (c.pemasukan ? c.nominal : -c.nominal));

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _syncFormWithSelected();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _judulController.dispose();
    _nominalController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _syncFormWithSelected() {
    final indices = _filteredSourceIndices;
    if (indices.isEmpty) {
      _selectedVisibleIndex = -1;
      _enterNewMode(notify: false);
      return;
    }

    if (_selectedVisibleIndex < 0 || _selectedVisibleIndex >= indices.length) {
      _selectedVisibleIndex = 0;
    }

    final item = _data[indices[_selectedVisibleIndex]];
    _isNewMode = false;
    _pemasukan = item.pemasukan;
    _judulController.text = item.judul;
    _nominalController.text = item.nominal.toString();
    _kategori = kategoriCatatanList.contains(item.kategori)
        ? item.kategori
        : kategoriCatatanList.first;
    _foto = fotoCatatanList.contains(item.foto)
        ? item.foto
        : fotoCatatanList.first;
    _tanggal = item.tanggal;
  }

  void _enterNewMode({bool notify = true}) {
    _isNewMode = true;
    _pemasukan = true;
    _judulController.clear();
    _nominalController.clear();
    _kategori = kategoriCatatanList.first;
    _foto = fotoCatatanList.first;
    _tanggal = DateTime.now();
    if (notify) {
      _tabController.animateTo(0);
      _showMessage('Mode tambah: isi form lalu tekan Simpan atau Tambah');
    }
  }

  Catatan? _buildValidatedCatatan() {
    final judul = _judulController.text.trim();
    final nominal = int.tryParse(_nominalController.text.trim()) ?? 0;

    if (judul.isEmpty) {
      _showMessage('Keterangan wajib diisi');
      return null;
    }
    if (nominal <= 0) {
      _showMessage('Nominal harus lebih dari 0');
      return null;
    }

    return Catatan(
      judul: judul,
      kategori: _kategori,
      nominal: nominal,
      pemasukan: _pemasukan,
      foto: _foto,
      tanggal: _tanggal,
    );
  }

  void _goToVisibleIndex(int targetIndex, {String? emptyMessage}) {
    final indices = _filteredSourceIndices;
    if (indices.isEmpty) {
      _showMessage(emptyMessage ?? 'Belum ada data catatan');
      return;
    }
    setState(() {
      _selectedVisibleIndex = targetIndex.clamp(0, indices.length - 1);
      _syncFormWithSelected();
    });
  }

  void _onFirst() => _goToVisibleIndex(0);

  void _onPrev() {
    if (_filteredSourceIndices.isEmpty) {
      _showMessage('Belum ada data catatan');
      return;
    }
    _goToVisibleIndex(_selectedVisibleIndex - 1);
  }

  void _onNext() {
    if (_filteredSourceIndices.isEmpty) {
      _showMessage('Belum ada data catatan');
      return;
    }
    _goToVisibleIndex(_selectedVisibleIndex + 1);
  }

  void _onLast() {
    final len = _filteredSourceIndices.length;
    _goToVisibleIndex(len - 1);
  }

  void _onRefresh() {
    setState(() {
      _searchQuery = '';
      if (_data.isNotEmpty && _selectedVisibleIndex < 0) {
        _selectedVisibleIndex = 0;
      }
      _syncFormWithSelected();
    });
    _showMessage('Data diperbarui');
  }

  void _onTambah() {
    if (!_isNewMode) {
      setState(() => _enterNewMode());
      return;
    }
    _saveNewCatatan();
  }

  void _saveNewCatatan() {
    final catatan = _buildValidatedCatatan();
    if (catatan == null) return;

    setState(() {
      _data.insert(0, catatan);
      _searchQuery = '';
      _selectedVisibleIndex = 0;
      _syncFormWithSelected();
    });
    _showMessage('Catatan berhasil ditambahkan');
  }

  void _onEdit() {
    final indices = _filteredSourceIndices;
    if (indices.isEmpty || _selectedVisibleIndex < 0) {
      _showMessage('Pilih data yang ingin diubah terlebih dahulu');
      return;
    }
    if (_isNewMode) {
      setState(() => _syncFormWithSelected());
      _tabController.animateTo(0);
      _showMessage('Silakan ubah data lalu tekan Edit atau Simpan Perubahan');
      return;
    }
    if (_tabController.index != 0) {
      _tabController.animateTo(0);
      return;
    }
    _saveEditedCatatan();
  }

  void _saveEditedCatatan() {
    final indices = _filteredSourceIndices;
    if (indices.isEmpty || _selectedVisibleIndex < 0) return;

    final updated = _buildValidatedCatatan();
    if (updated == null) return;

    final sourceIdx = indices[_selectedVisibleIndex];
    setState(() {
      _data[sourceIdx] = updated;
      _syncFormWithSelected();
    });
    _showMessage('Catatan berhasil diperbarui');
  }

  Future<void> _onHapus() async {
    final indices = _filteredSourceIndices;
    if (indices.isEmpty || _selectedVisibleIndex < 0) {
      _showMessage('Tidak ada catatan yang dipilih');
      return;
    }

    final sourceIdx = indices[_selectedVisibleIndex];
    final target = _data[sourceIdx];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Catatan?'),
        content: Text('Yakin ingin menghapus "${target.judul}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.merah),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _data.removeAt(sourceIdx);
      final remaining = _filteredSourceIndices;
      if (remaining.isEmpty) {
        _selectedVisibleIndex = -1;
      } else if (_selectedVisibleIndex >= remaining.length) {
        _selectedVisibleIndex = remaining.length - 1;
      }
      _syncFormWithSelected();
    });
    _showMessage('Catatan "${target.judul}" dihapus');
  }

  Future<void> _onCari() async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _CariDialog(initialQuery: _searchQuery),
    );

    if (result == null || !mounted) return;

    setState(() {
      _searchQuery = result.trim();
      _selectedVisibleIndex = _filteredSourceIndices.isEmpty ? -1 : 0;
      _syncFormWithSelected();
    });
    _tabController.animateTo(1);
  }

  Future<void> _pickTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _tanggal = picked);
    }
  }

  String _formatDate(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}';

  Widget _buildFotoPreview(String fotoKey, {double size = 56}) {
    if (fotoKey == 'Logo PANEN') {
      return Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.hijauPucat,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDCEBDD)),
        ),
        child: Image.asset('assets/image/logo_panen_nobg.png',
            fit: BoxFit.contain),
      );
    }

    final (IconData icon, Color color) = switch (fotoKey) {
      'Cabai & Sayur' => (Icons.local_florist, AppColors.merah),
      'Padi & Palawija' => (Icons.grass, AppColors.hijau),
      'Pupuk & Nutrisi' => (Icons.science, AppColors.emas),
      'Alat Tani' => (Icons.agriculture, AppColors.hijauTua),
      _ => (Icons.photo_camera, AppColors.hijau),
    };

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Icon(icon, color: color, size: size * 0.52),
    );
  }

  Widget _buildDataFormTab() {
    final indices = _filteredSourceIndices;
    final statusLabel = _isNewMode
        ? 'Mode: Tambah Data Baru'
        : indices.isEmpty
            ? 'Belum ada data'
            : 'Data ${_selectedVisibleIndex + 1} dari ${indices.length}';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _isNewMode
                            ? AppColors.emas.withValues(alpha: 0.18)
                            : AppColors.hijauPucat,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _isNewMode
                              ? const Color(0xFF8D5B00)
                              : AppColors.hijauTua,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (!_isNewMode)
                      TextButton.icon(
                        onPressed: () => setState(() => _enterNewMode()),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Baru'),
                      )
                    else if (indices.isNotEmpty)
                      TextButton(
                        onPressed: () =>
                            setState(() => _syncFormWithSelected()),
                        child: const Text('Batal'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.arrow_downward),
                        label: Text('Pemasukan'),
                      ),
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.arrow_upward),
                        label: Text('Pengeluaran'),
                      ),
                    ],
                    selected: {_pemasukan},
                    onSelectionChanged: (s) =>
                        setState(() => _pemasukan = s.first),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _judulController,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan Catatan',
                    hintText: 'Contoh: Panen cabai 120 kg',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.edit_note),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('kategori-$_kategori'),
                  initialValue: _kategori,
                  decoration: const InputDecoration(
                    labelText: 'Kategori Pertanian',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: kategoriCatatanList
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _kategori = val);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nominalController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Nominal (Rp)',
                    hintText: 'Contoh: 450000',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(4),
                  onTap: _pickTanggal,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(_formatDate(_tanggal)),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _buildFotoPreview(_foto, size: 58),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: ValueKey('foto-$_foto'),
                        initialValue: _foto,
                        decoration: const InputDecoration(
                          labelText: 'Foto / Dokumentasi',
                          border: OutlineInputBorder(),
                        ),
                        items: fotoCatatanList
                            .map((f) =>
                                DropdownMenuItem(value: f, child: Text(f)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _foto = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed:
                        _isNewMode ? _saveNewCatatan : _saveEditedCatatan,
                    icon: Icon(_isNewMode ? Icons.save : Icons.check_circle),
                    label: Text(
                      _isNewMode ? 'Simpan Catatan Baru' : 'Simpan Perubahan',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildListDataTab() {
    final untung = _saldo >= 0;
    final indices = _filteredSourceIndices;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [AppColors.hijauTua, AppColors.hijauMuda]),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(untung ? 'Untung Musim Ini' : 'Rugi Musim Ini',
                  style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 6),
              Text(
                formatRupiah(_saldo),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        if (_searchQuery.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            color: AppColors.hijauPucat,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.filter_alt,
                      size: 18, color: AppColors.hijauTua),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Filter: "$_searchQuery" (${indices.length} data)',
                      style: const TextStyle(color: AppColors.hijauTua),
                    ),
                  ),
                  TextButton(
                    onPressed: _onRefresh,
                    child: const Text('Reset'),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (indices.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('Belum ada data catatan')),
            ),
          )
        else
          Card(
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                showCheckboxColumn: false,
                headingRowColor: WidgetStateProperty.all(AppColors.hijauPucat),
                columns: const [
                  DataColumn(label: Text('No')),
                  DataColumn(label: Text('Foto')),
                  DataColumn(label: Text('Keterangan')),
                  DataColumn(label: Text('Kategori')),
                  DataColumn(label: Text('Jenis')),
                  DataColumn(label: Text('Nominal'), numeric: true),
                  DataColumn(label: Text('Tanggal')),
                ],
                rows: List.generate(indices.length, (visibleIdx) {
                  final c = _data[indices[visibleIdx]];
                  final isSelected =
                      !_isNewMode && visibleIdx == _selectedVisibleIndex;
                  final warna = c.pemasukan ? AppColors.hijau : AppColors.merah;

                  return DataRow(
                    selected: isSelected,
                    color: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return AppColors.hijauPucat.withValues(alpha: 0.7);
                      }
                      return null;
                    }),
                    onSelectChanged: (_) {
                      _goToVisibleIndex(visibleIdx);
                    },
                    cells: [
                      DataCell(Text('${visibleIdx + 1}')),
                      DataCell(_buildFotoPreview(c.foto, size: 36)),
                      DataCell(Text(c.judul)),
                      DataCell(Text(c.kategori)),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: warna.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            c.pemasukan ? 'Masuk' : 'Keluar',
                            style: TextStyle(
                              color: warna,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          '${c.pemasukan ? '+' : '-'}${formatRupiah(c.nominal)}',
                          style: TextStyle(
                            color: warna,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      DataCell(Text(_formatDate(c.tanggal))),
                    ],
                  );
                }),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCrudBar() {
    final actions = [
      (icon: Icons.first_page, label: 'First', onTap: _onFirst, danger: false),
      (icon: Icons.chevron_left, label: 'Prev', onTap: _onPrev, danger: false),
      (icon: Icons.chevron_right, label: 'Next', onTap: _onNext, danger: false),
      (icon: Icons.last_page, label: 'Last', onTap: _onLast, danger: false),
      (icon: Icons.refresh, label: 'Refresh', onTap: _onRefresh, danger: false),
      (
        icon: Icons.add_circle_outline,
        label: 'Tambah',
        onTap: _onTambah,
        danger: false
      ),
      (icon: Icons.edit_outlined, label: 'Edit', onTap: _onEdit, danger: false),
      (
        icon: Icons.delete_outline,
        label: 'Hapus',
        onTap: _onHapus,
        danger: true
      ),
      (icon: Icons.search, label: 'Cari', onTap: _onCari, danger: false),
    ];

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFDCEBDD))),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: actions
              .map(
                (a) => _CrudActionButton(
                  icon: a.icon,
                  label: a.label,
                  color: a.danger ? AppColors.merah : AppColors.hijauTua,
                  onTap: a.onTap,
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(_appBarTitle),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: AppColors.emas,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Data'),
            Tab(text: 'List Data'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDataFormTab(),
          _buildListDataTab(),
        ],
      ),
      bottomNavigationBar: _buildCrudBar(),
    );
  }
}

class _CrudActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _CrudActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CariDialog extends StatefulWidget {
  final String initialQuery;

  const _CariDialog({required this.initialQuery});

  @override
  State<_CariDialog> createState() => _CariDialogState();
}

class _CariDialogState extends State<_CariDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cari Catatan'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          labelText: 'Kata kunci (keterangan / kategori)',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
        ),
        onSubmitted: (val) => Navigator.pop(context, val),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, ''),
          child: const Text('Reset'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Cari'),
        ),
      ],
    );
  }
}
