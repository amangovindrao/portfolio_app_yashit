import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_os/shared/domain/query_params.dart';
import 'package:portfolio_os/shared/models/enums.dart';

void main() {
  group('QueryParams', () {
    test('range is derived from page and pageSize', () {
      const p = QueryParams(page: 2, pageSize: 20);
      expect(p.rangeFrom, 40);
      expect(p.rangeTo, 59);
    });

    test('copyWith can clear the search term', () {
      const p = QueryParams(search: 'flutter');
      expect(p.copyWith(clearSearch: true).search, isNull);
      expect(p.copyWith(search: 'dart').search, 'dart');
    });

    test('copyWith updates statuses and page', () {
      const p = QueryParams();
      final next = p.copyWith(statuses: {RecordStatus.archived}, page: 3);
      expect(next.statuses, {RecordStatus.archived});
      expect(next.page, 3);
    });
  });

  group('PageResult', () {
    test('empty has no items and no more pages', () {
      const r = PageResult<int>.empty();
      expect(r.items, isEmpty);
      expect(r.hasMore, isFalse);
    });

    test('mapItems transforms items and preserves paging flags', () {
      const r = PageResult<int>(
        items: [1, 2, 3],
        page: 1,
        pageSize: 3,
        hasMore: true,
      );
      final mapped = r.mapItems((i) => i * 2);
      expect(mapped.items, [2, 4, 6]);
      expect(mapped.hasMore, isTrue);
      expect(mapped.page, 1);
    });
  });
}
