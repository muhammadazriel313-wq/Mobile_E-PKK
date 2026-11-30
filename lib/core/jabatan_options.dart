/// Pilihan Jabatan untuk Buku Kegiatan Bidang Umum.
/// Harus sama persis dengan daftar di backend (App\Support\JabatanKegiatan).
const List<String> kJabatanOptions = [
  'Ketua',
  'Ketua Bidang 1',
  'Ketua Bidang 2',
  'Ketua Bidang 3',
  'Ketua Bidang 4',
  'Ketua Pokja 1',
  'Ketua Pokja 2',
  'Ketua Pokja 3',
  'Ketua Pokja 4',
  'Anggota Pokja 1',
  'Anggota Pokja 2',
  'Anggota Pokja 3',
  'Anggota Pokja 4',
  'Sekretaris',
  'Bendahara',
];

/// id_organization akun Bidang Umum. Kolom Jabatan hanya muncul untuk akun ini.
const String kIdOrganisasiBidangUmum = '5';

/// ROMAWI: tampilan jabatan di UI, angka diganti angka Romawi
/// (mis. "Ketua Bidang 1" -> "Ketua Bidang I").
/// Nilai asli tetap dikirim ke backend apa adanya; hanya tampilan yang berubah.
String jabatanLabel(String jabatan) {
  return jabatan.replaceAllMapped(RegExp(r'\b(\d+)\b'), (m) {
    final n = int.parse(m.group(1)!);
    return _toRoman(n) ?? m.group(0)!;
  });
}

String? _toRoman(int n) {
  if (n <= 0 || n >= 4000) return null;
  const values = [1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1];
  const symbols = ['M', 'CM', 'D', 'CD', 'C', 'XC', 'L', 'XL', 'X', 'IX', 'V', 'IV', 'I'];
  final buffer = StringBuffer();
  for (var i = 0; i < values.length; i++) {
    while (n >= values[i]) {
      buffer.write(symbols[i]);
      n -= values[i];
    }
  }
  return buffer.toString();
}