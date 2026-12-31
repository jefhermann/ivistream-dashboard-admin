import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  group('Validators', () {
    test('required', () {
      final v = Validators.required('obligatoire');
      expect(v(''), 'obligatoire');
      expect(v('  '), 'obligatoire');
      expect(v('a'), isNull);
    });

    test('url facultative', () {
      final v = Validators.url('invalide');
      expect(v(''), isNull);
      expect(v('https://ivi.tv/a.png'), isNull);
      expect(v('a.png'), 'invalide');
    });

    test('email', () {
      final v = Validators.email('invalide');
      expect(v('jean@ivistream.com'), isNull);
      expect(v('jean@'), 'invalide');
      expect(Validators.email('invalide', optional: true)(''), isNull);
    });

    test('integer avec bornes', () {
      final v = Validators.integer('ko', min: 1, max: 365);
      expect(v('30'), isNull);
      expect(v('0'), 'ko');
      expect(v('abc'), 'ko');
      expect(v(''), isNull);
    });
  });

  group('AmountUtil', () {
    test('duration', () {
      expect(AmountUtil.duration(45), '45 min');
      expect(AmountUtil.duration(120), '2 h');
      expect(AmountUtil.duration(125), '2 h 5 min');
    });

    test('money contient la devise', () {
      expect(AmountUtil.money(1500), endsWith('XOF'));
    });
  });

  group('StringX', () {
    test('initials', () {
      expect('Jean Dupont'.initials, 'JD');
      expect('jean'.initials, 'J');
      expect('  '.initials, '?');
    });

    test('NullableStringX', () {
      const empty = '';
      expect(empty.trimmedOrNull, isNull);
      expect(' a '.trimmedOrNull, 'a');
      expect(empty.or('x'), 'x');
    });
  });

  group('PageQuery', () {
    test('une nouvelle recherche revient en page 1', () {
      const query = PageQuery(page: 4, search: 'a');
      final next = query.withSearch('b');
      expect(next.page, 1);
      expect(next.search, 'b');
      expect(query.withSearch('  ').search, isNull);
    });
  });

  test('TimecodeUtil format et parse', () {
    expect(TimecodeUtil.format(95), '1:35');
    expect(TimecodeUtil.format(3725), '1:02:05');
    expect(TimecodeUtil.parse('95'), 95);
    expect(TimecodeUtil.parse('1:35'), 95);
    expect(TimecodeUtil.parse('1:02:05'), 3725);
    expect(TimecodeUtil.parse('1:75'), isNull);
    expect(TimecodeUtil.parse('abc'), isNull);
  });
}
