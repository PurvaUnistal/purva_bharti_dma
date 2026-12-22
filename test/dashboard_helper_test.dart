import 'package:flutter_test/flutter_test.dart';
import 'package:pbg_app/ExportFile/export_file.dart';

void main() {
  group('DashboardHelper.parseConstantMap', () {
    test('parses Map and normalizes non-string values for mapToList models', () {
      final parsed = DashboardHelper.parseConstantMap(
        {'0': 'No', '1': 1},
        tag: 'GetAcceptConversionPolicyModel',
      );
      expect(parsed, isNotNull);

      final items = GetAcceptConversionPolicyModel.mapToList(parsed!);
      expect(items.length, 2);
      expect(items[0].key, '0');
      expect(items[0].value, 'No');
      expect(items[1].value, '1');
    });

    test('decodes JSON string object for GetSocietyAllowModel.mapToList', () {
      final parsed = DashboardHelper.parseConstantMap(
        '{"1":"Yes","0":"No"}',
        tag: 'GetSocietyAllowModel',
      );
      expect(parsed, isNotNull);

      final items = GetSocietyAllowModel.mapToList(parsed!);
      expect(items.length, 2);
      expect(items.first.key, '1');
      expect(items.first.value, 'Yes');
    });

    test('returns null cleanly on plain strings, empty strings, or error maps', () {
      expect(DashboardHelper.parseConstantMap('', tag: 'empty'), isNull);
      expect(DashboardHelper.parseConstantMap('null', tag: 'nullStr'), isNull);
      expect(
        DashboardHelper.parseConstantMap(
          'No data found',
          tag: 'GetAcceptConversionPolicyModel',
        ),
        isNull,
      );
      expect(
        DashboardHelper.parseConstantMap(
          {'error': true, 'message': 'Not found'},
          tag: 'GetSocietyAllowModel',
        ),
        isNull,
      );
      expect(DashboardHelper.parseConstantMap(<dynamic>[], tag: 'emptyList'), isNull);
    });
  });

  group('DashboardHelper.parseListResponse', () {
    test('decodes JSON array strings, unwraps maps, and ignores plain strings', () {
      expect(
        DashboardHelper.parseListResponse('[{"id":"1"}]', tag: 'district'),
        equals([
          {'id': '1'},
        ]),
      );
      expect(
        DashboardHelper.parseListResponse(
          {
            'data': ['SBI', 'HDFC'],
          },
          tag: 'banks',
        ),
        equals(['SBI', 'HDFC']),
      );
      expect(
        DashboardHelper.parseListResponse('Server error', tag: 'banks'),
        isEmpty,
      );
    });
  });
}
