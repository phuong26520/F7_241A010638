import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:f7_ghi_chu/data/cai_dat.dart';
import 'package:f7_ghi_chu/main.dart';

void main() {
  testWidgets('Hiển thị màn hình ghi chú', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await CaiDat.instance.khoiTao();
    await tester.pumpWidget(const UngDungGhiChu(boQuaCaiDat: true));
    expect(find.textContaining('Ghi chú'), findsWidgets);
  });
}
