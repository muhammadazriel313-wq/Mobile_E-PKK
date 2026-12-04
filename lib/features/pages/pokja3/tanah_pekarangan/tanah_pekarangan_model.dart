class TanahPekaranganItem {
  final int? id;
  final int? laporanId;
  final String kategori;
  final String komoditi;
  final int jumlah;

  TanahPekaranganItem({
    this.id,
    this.laporanId,
    required this.kategori,
    required this.komoditi,
    required this.jumlah,
  });

  factory TanahPekaranganItem.fromJson(Map<String, dynamic> json) {
    return TanahPekaranganItem(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      laporanId: json['laporan_id'] is int
          ? json['laporan_id']
          : int.tryParse('${json['laporan_id']}'),
      kategori: json['kategori']?.toString() ?? '',
      komoditi: json['komoditi']?.toString() ?? '',
      jumlah: json['jumlah'] is int
          ? json['jumlah']
          : int.tryParse('${json['jumlah']}') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kategori': kategori,
      'komoditi': komoditi,
      'jumlah': jumlah,
    };
  }
}

class TanahPekaranganReport {
  final int id;
  final int idUser;
  final int? kecamatanId;
  final int? desaId;
  final String? catatan;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<TanahPekaranganItem> items;

  TanahPekaranganReport({
    required this.id,
    required this.idUser,
    this.kecamatanId,
    this.desaId,
    this.catatan,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.items,
  });

  factory TanahPekaranganReport.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return TanahPekaranganReport(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      idUser: json['id_user'] is int
          ? json['id_user']
          : int.tryParse('${json['id_user']}') ?? 0,
      kecamatanId: json['kecamatan_id'] == null
          ? null
          : (json['kecamatan_id'] is int
              ? json['kecamatan_id']
              : int.tryParse('${json['kecamatan_id']}')),
      desaId: json['desa_id'] == null
          ? null
          : (json['desa_id'] is int
              ? json['desa_id']
              : int.tryParse('${json['desa_id']}')),
      catatan: json['catatan']?.toString(),
      status: json['status']?.toString() ?? 'Menunggu',
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
              DateTime.now(),
      updatedAt:
          DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
              DateTime.now(),
      items: rawItems
          .map(
            (e) => TanahPekaranganItem.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
    );
  }
}
