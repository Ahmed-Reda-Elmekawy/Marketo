import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/local_store.dart';

/// Locally saved favourite product ids.
class FavouritesCubit extends Cubit<List<String>> {
  FavouritesCubit() : super(_load());

  static List<String> _load() {
    return LocalStore.instance
        .getJsonList(StoreKeys.favourites)
        .map((dynamic id) => '$id')
        .toList(growable: false);
  }

  bool isFavourite(String productId) => state.contains(productId);

  Future<void> toggle(String productId) async {
    final List<String> next = List<String>.of(state);
    if (next.contains(productId)) {
      next.remove(productId);
    } else {
      next.add(productId);
    }
    await _persist(next);
  }

  Future<void> remove(String productId) async {
    final List<String> next =
        state.where((String id) => id != productId).toList();
    await _persist(next);
  }

  Future<void> _persist(List<String> next) async {
    emit(List<String>.unmodifiable(next));
    await LocalStore.instance.setJson(StoreKeys.favourites, next);
  }
}
