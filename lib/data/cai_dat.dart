import 'package:shared_preferences/shared_preferences.dart';

enum KieuSapXep { moiNhat, tieuDe }

class CaiDat {
  CaiDat._tao();
  static final CaiDat instance = CaiDat._tao();

  static const _kCheDoToi = 'che_do_toi';
  static const _kSapXep = 'sap_xep';
  static const _kSoLanMo = 'so_lan_mo';

  SharedPreferences? _pref;

  Future<void> khoiTao() async {
    _pref ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    final p = _pref;
    if (p == null) {
      throw StateError('Chưa gọi CaiDat.instance.khoiTao() trong main()');
    }
    return p;
  }

  bool get cheDoToi => _p.getBool(_kCheDoToi) ?? false;
  Future<void> datCheDoToi(bool value) => _p.setBool(_kCheDoToi, value);

  KieuSapXep get sapXep {
    final index = _p.getInt(_kSapXep) ?? 0;
    return index >= 0 && index < KieuSapXep.values.length
        ? KieuSapXep.values[index]
        : KieuSapXep.moiNhat;
  }

  Future<void> datSapXep(KieuSapXep value) => _p.setInt(_kSapXep, value.index);

  int get soLanMo => _p.getInt(_kSoLanMo) ?? 0;
  Future<void> tangSoLanMo() => _p.setInt(_kSoLanMo, soLanMo + 1);
}
