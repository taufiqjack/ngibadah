import 'package:flutter_test/flutter_test.dart';
import 'package:monggo_sholat/models/read_surah_model.dart';
import 'package:monggo_sholat/models/surah_model_new.dart';

Map<String, dynamic> _surah(int number) => {
      'nomor': number,
      'nama': 'asma',
      'namaLatin': 'Nama',
      'jumlahAyat': 1,
      'tempatTurun': 'Mekah',
      'arti': 'Arti',
      'deskripsi': 'deskripsi',
      'audioFull': {'01': 'one.mp3', '05': 'five.mp3'},
      'ayat': [
        {'nomorAyat': 1, 'teksArab': 'arab', 'teksIndonesia': 'terjemah'}
      ],
    };

void main() {
  test('parses a surah from the API', () {
    final surah = ReadSurahModel.fromApi(_surah(2));
    expect(surah.name, 'Nama');
    expect(surah.ayahs!.single.arab, 'arab');
    expect(surah.ayahs!.single.translation, 'terjemah');
    expect(surah.ayahs!.single.number!.inSurah, 1);
  });

  test('only Al-Fatihah and At-Taubah have no separate basmalah', () {
    expect(ReadSurahModel.fromApi(_surah(1)).bismillah, isNull);
    expect(ReadSurahModel.fromApi(_surah(9)).bismillah, isNull);
    expect(ReadSurahModel.fromApi(_surah(2)).bismillah, isNotNull);
  });

  test('parses a surah list entry from the API', () {
    final surah = SurahModelNova.fromApi(_surah(2));
    expect(surah.nomor, '2');
    expect(surah.nama, 'Nama');
    expect(surah.asma, 'asma');
    expect(surah.audio, 'five.mp3');
  });
}
