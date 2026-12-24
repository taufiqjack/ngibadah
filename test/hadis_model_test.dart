import 'package:flutter_test/flutter_test.dart';
import 'package:monggo_sholat/models/hadis_detail_model.dart';
import 'package:monggo_sholat/models/list_hadis_model.dart';

void main() {
  test('parses a book from the API list', () {
    final book = HadisLocalModel.fromApi(
        {'name': 'Abu Dawud', 'slug': 'abu-dawud', 'total': 4419});
    expect(book.toJson(),
        {'name': 'Abu Dawud', 'id': 'abu-dawud', 'available': 4419});
  });

  test('parses a book detail from the API', () {
    final data = HadisDetailModel.fromApi({
      'name': 'Muslim',
      'slug': 'muslim',
      'total': 4930,
      'items': [
        {'number': 1, 'arab': 'arab', 'id': 'terjemah'}
      ],
    }).data!;
    expect(data.id, 'muslim');
    expect(data.available, 4930);
    expect(data.hadiths!.single.id, 'terjemah');
  });
}
