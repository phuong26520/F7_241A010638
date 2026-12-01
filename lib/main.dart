import 'package:flutter/material.dart';

import 'data/cai_dat.dart';
import 'data/csdl.dart';
import 'models/ghi_chu.dart';

const String mssv = '241A010638';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CaiDat.instance.khoiTao();
  await CaiDat.instance.tangSoLanMo();
  runApp(const UngDungGhiChu());
}

class UngDungGhiChu extends StatefulWidget {
  final bool boQuaCaiDat;
  const UngDungGhiChu({super.key, this.boQuaCaiDat = false});

  @override
  State<UngDungGhiChu> createState() => _UngDungGhiChuState();
}

class _UngDungGhiChuState extends State<UngDungGhiChu> {
  bool _toi = false;

  @override
  void initState() {
    super.initState();
    if (!widget.boQuaCaiDat) _toi = CaiDat.instance.cheDoToi;
  }

  void _doiCheDo(bool value) {
    setState(() => _toi = value);
    if (!widget.boQuaCaiDat) CaiDat.instance.datCheDoToi(value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'F7 Ghi chú – $mssv',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF1C5D99)),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF1C5D99),
        brightness: Brightness.dark,
      ),
      themeMode: _toi ? ThemeMode.dark : ThemeMode.light,
      home: ManDanhSach(toi: _toi, onDoiCheDo: _doiCheDo),
    );
  }
}

class ManDanhSach extends StatefulWidget {
  final bool toi;
  final ValueChanged<bool> onDoiCheDo;
  const ManDanhSach({super.key, required this.toi, required this.onDoiCheDo});

  @override
  State<ManDanhSach> createState() => _ManDanhSachState();
}

class _ManDanhSachState extends State<ManDanhSach> {
  final _timCtl = TextEditingController();
  String _tuKhoa = '';
  KieuSapXep _sapXep = KieuSapXep.moiNhat;
  int _lanNap = 0;
  late Future<List<GhiChu>> _tuongLai;

  @override
  void initState() {
    super.initState();
    _sapXep = CaiDat.instance.sapXep;
    _tuongLai = _truyVan();
  }

  Future<List<GhiChu>> _truyVan() => Csdl.instance.danhSach(
        tuKhoa: _tuKhoa,
        theoTieuDe: _sapXep == KieuSapXep.tieuDe,
      );

  void _napLai() {
    setState(() {
      _lanNap++;
      _tuongLai = _truyVan();
    });
  }

  @override
  void dispose() {
    _timCtl.dispose();
    super.dispose();
  }

  Future<void> _moSoan({GhiChu? ghiChu}) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ManSoan(ghiChu: ghiChu)),
    );
    if (mounted && saved == true) _napLai();
  }

  Future<void> _xoa(GhiChu gc) async {
    await Csdl.instance.xoa(gc.id!);
    if (!mounted) return;
    _napLai();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Đã xóa "${gc.tieuDe}"'),
        action: SnackBarAction(
          label: 'Hoàn tác',
          onPressed: () async {
            await Csdl.instance.them(GhiChu(
              tieuDe: gc.tieuDe,
              noiDung: gc.noiDung,
              ghim: gc.ghim,
              capNhatLuc: gc.capNhatLuc,
            ));
            if (mounted) _napLai();
          },
        ),
      ));
  }

  Future<void> _doiGhim(GhiChu gc) async {
    await Csdl.instance.doiGhim(gc.id!, !gc.ghim);
    if (mounted) _napLai();
  }

  Future<void> _xoaHet() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa toàn bộ?'),
        content: const Text('Thao tác này không hoàn tác được.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xóa hết')),
        ],
      ),
    );
    if (ok != true) return;
    final n = await Csdl.instance.xoaHet();
    if (!mounted) return;
    _napLai();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đã xóa $n ghi chú')));
  }

  void _doiSapXep(KieuSapXep value) {
    CaiDat.instance.datSapXep(value);
    setState(() {
      _sapXep = value;
      _tuongLai = _truyVan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ghi chú – $mssv'),
        actions: [
          IconButton(
            tooltip: widget.toi ? 'Chế độ sáng' : 'Chế độ tối',
            icon: Icon(widget.toi ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => widget.onDoiCheDo(!widget.toi),
          ),
          PopupMenuButton<KieuSapXep>(
            initialValue: _sapXep,
            onSelected: _doiSapXep,
            itemBuilder: (_) => const [
              PopupMenuItem(value: KieuSapXep.moiNhat, child: Text('Mới nhất trước')),
              PopupMenuItem(value: KieuSapXep.tieuDe, child: Text('Theo tiêu đề A-Z')),
            ],
          ),
          IconButton(icon: const Icon(Icons.delete_sweep), onPressed: _xoaHet),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: SearchBar(
              controller: _timCtl,
              hintText: 'Tìm trong tiêu đề và nội dung…',
              leading: const Icon(Icons.search),
              trailing: [
                if (_tuKhoa.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _timCtl.clear();
                      _tuKhoa = '';
                      _napLai();
                    },
                  ),
              ],
              onChanged: (value) {
                _tuKhoa = value;
                _napLai();
              },
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<GhiChu>>(
        key: ValueKey(_lanNap),
        future: _tuongLai,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text('Lỗi đọc CSDL: ${snap.error}'));
          final notes = snap.data ?? const <GhiChu>[];
          if (notes.isEmpty) {
            return Center(child: Text(_tuKhoa.isEmpty ? 'Chưa có ghi chú nào.' : 'Không tìm thấy ghi chú.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: notes.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final gc = notes[index];
              return Dismissible(
                key: ValueKey(gc.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) => _xoa(gc),
                child: ListTile(
                  leading: IconButton(
                    icon: Icon(gc.ghim ? Icons.push_pin : Icons.push_pin_outlined),
                    onPressed: () => _doiGhim(gc),
                  ),
                  title: Text(gc.tieuDe, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(gc.noiDung.isEmpty ? '(trống)' : gc.noiDung, maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: Text(gc.thoiGianNgan),
                  onTap: () => _moSoan(ghiChu: gc),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _moSoan(),
        icon: const Icon(Icons.add),
        label: const Text('Ghi chú mới'),
      ),
    );
  }
}

class ManSoan extends StatefulWidget {
  final GhiChu? ghiChu;
  const ManSoan({super.key, this.ghiChu});

  @override
  State<ManSoan> createState() => _ManSoanState();
}

class _ManSoanState extends State<ManSoan> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tieuDeCtl;
  late final TextEditingController _noiDungCtl;
  bool _dangLuu = false;

  bool get _laSua => widget.ghiChu != null;

  @override
  void initState() {
    super.initState();
    _tieuDeCtl = TextEditingController(text: widget.ghiChu?.tieuDe ?? '');
    _noiDungCtl = TextEditingController(text: widget.ghiChu?.noiDung ?? '');
  }

  @override
  void dispose() {
    _tieuDeCtl.dispose();
    _noiDungCtl.dispose();
    super.dispose();
  }

  Future<void> _luu() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _dangLuu = true);
    final tieuDe = _tieuDeCtl.text.trim();
    final noiDung = _noiDungCtl.text.trim();
    final now = DateTime.now();
    if (_laSua) {
      await Csdl.instance.capNhat(widget.ghiChu!.copyWith(
        tieuDe: tieuDe,
        noiDung: noiDung,
        capNhatLuc: now,
      ));
    } else {
      await Csdl.instance.them(GhiChu(tieuDe: tieuDe, noiDung: noiDung, capNhatLuc: now));
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_laSua ? 'Sửa ghi chú' : 'Ghi chú mới'),
        actions: [IconButton(icon: const Icon(Icons.check), onPressed: _dangLuu ? null : _luu)],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _tieuDeCtl,
              autofocus: !_laSua,
              decoration: const InputDecoration(labelText: 'Tiêu đề *', border: OutlineInputBorder()),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Chưa nhập tiêu đề';
                if (value.trim().length > 80) return 'Tiêu đề tối đa 80 ký tự';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noiDungCtl,
              minLines: 8,
              maxLines: 20,
              decoration: const InputDecoration(labelText: 'Nội dung', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _dangLuu ? null : _luu,
              icon: const Icon(Icons.save),
              label: Text(_laSua ? 'Cập nhật' : 'Lưu'),
            ),
          ],
        ),
      ),
    );
  }
}
