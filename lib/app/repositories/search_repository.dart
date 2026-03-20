import 'package:algolia_helper_flutter/algolia_helper_flutter.dart';
import 'package:semesta/public/helpers/class_helper.dart';
import 'package:semesta/public/utils/type_def.dart';

typedef FindSate = SearchState Function(SearchState state);

class SearchRepository<T> {
  final HitsSearcher searcher;
  final T Function(AsMap map) fromState;
  SearchRepository(this.searcher, this.fromState);

  Sync<HitsPage<T>> syncSearch() => searcher.responses.map((event) {
    return HitsPage<T>.fromResponse(event, fromState);
  });

  // Waits<HitsPage<T>> searchPage() {
  //   HitsPage<T>.fromResponse(event, fromState);
  // }

  void query(String input) => searcher.query(input);
  void apply(FindSate config) => searcher.applyState(config);
  void dispose() => searcher.dispose();
}
