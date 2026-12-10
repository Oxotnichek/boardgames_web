import '../models/designer.dart';
import '../models/genre.dart';
import '../models/publisher.dart';

final catalogCache = CatalogCache();

class CatalogCache {
  List<Publisher>? _publishers;
  bool _publishersIncludeDeleted = false;

  List<Genre>? _genres;
  bool _genresIncludeDeleted = false;

  List<Designer>? _designers;
  bool _designersIncludeDeleted = false;

  void invalidate() {
    _publishers = null;
    _genres = null;
    _designers = null;
  }

  Future<List<Publisher>> getOrLoadPublishers(
    Future<List<Publisher>> Function() loader, {
    bool includeDeleted = false,
  }) async {
    if (_publishers != null && _publishersIncludeDeleted == includeDeleted) {
      return _publishers!;
    }
    final loaded = await loader();
    _publishers = loaded;
    _publishersIncludeDeleted = includeDeleted;
    return loaded;
  }

  Future<List<Genre>> getOrLoadGenres(
    Future<List<Genre>> Function() loader, {
    bool includeDeleted = false,
  }) async {
    if (_genres != null && _genresIncludeDeleted == includeDeleted) {
      return _genres!;
    }
    final loaded = await loader();
    _genres = loaded;
    _genresIncludeDeleted = includeDeleted;
    return loaded;
  }

  Future<List<Designer>> getOrLoadDesigners(
    Future<List<Designer>> Function() loader, {
    bool includeDeleted = false,
  }) async {
    if (_designers != null && _designersIncludeDeleted == includeDeleted) {
      return _designers!;
    }
    final loaded = await loader();
    _designers = loaded;
    _designersIncludeDeleted = includeDeleted;
    return loaded;
  }
}
