class GhiChu {
  final int? id;
  final String tieuDe;
  final String noiDung;
  final bool ghim;
  final DateTime capNhatLuc;

  const GhiChu({
    this.id,
    required this.tieuDe,
    required this.noiDung,
    this.ghim = false,
    required this.capNhatLuc,
  });

  GhiChu copyWith({
    int? id,
    String? tieuDe,
    String? noiDung,
    bool? ghim,
    DateTime? capNhatLuc,
  }) => GhiChu(
        id: id ?? this.id,
        tieuDe: tieuDe ?? this.tieuDe,
        noiDung: noiDung ?? this.noiDung,
        ghim: ghim ?? this.ghim,
        capNhatLuc: capNhatLuc ?? this.capNhatLuc,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'tieu_de': tieuDe,
        'noi_dung': noiDung,
        'ghim': ghim ? 1 : 0,
        'cap_nhat_luc': capNhatLuc.millisecondsSinceEpoch,
      };

  factory GhiChu.fromMap(Map<String, Object?> map) => GhiChu(
        id: map['id'] as int?,
        tieuDe: map['tieu_de'] as String? ?? '',
        noiDung: map['noi_dung'] as String? ?? '',
        ghim: (map['ghim'] as int? ?? 0) == 1,
        capNhatLuc: DateTime.fromMillisecondsSinceEpoch(
          map['cap_nhat_luc'] as int? ?? 0,
        ),
      );

  String get thoiGianNgan =>
      '${capNhatLuc.hour.toString().padLeft(2, '0')}:${capNhatLuc.minute.toString().padLeft(2, '0')} · ${capNhatLuc.day}/${capNhatLuc.month}';
}
