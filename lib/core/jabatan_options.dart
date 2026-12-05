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

/// Label tampilan (angka Romawi) untuk dropdown Jabatan.
/// Nilai yang disimpan/dikirim ke backend tetap memakai kJabatanOptions
/// agar validasi backend tidak berubah.
const Map<String, String> kJabatanLabel = {
  'Ketua Bidang 1': 'Ketua Bidang I',
  'Ketua Bidang 2': 'Ketua Bidang II',
  'Ketua Bidang 3': 'Ketua Bidang III',
  'Ketua Bidang 4': 'Ketua Bidang IV',
  'Ketua Pokja 1': 'Ketua Pokja I',
  'Ketua Pokja 2': 'Ketua Pokja II',
  'Ketua Pokja 3': 'Ketua Pokja III',
  'Ketua Pokja 4': 'Ketua Pokja IV',
  'Anggota Pokja 1': 'Anggota Pokja I',
  'Anggota Pokja 2': 'Anggota Pokja II',
  'Anggota Pokja 3': 'Anggota Pokja III',
  'Anggota Pokja 4': 'Anggota Pokja IV',
};

String labelJabatan(String jabatan) => kJabatanLabel[jabatan] ?? jabatan;

/// id_organization akun Bidang Umum. Kolom Jabatan hanya muncul untuk akun ini.
const String kIdOrganisasiBidangUmum = '5';
