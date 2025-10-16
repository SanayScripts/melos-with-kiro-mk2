import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class CustomCacheManager extends CacheManager with ImageCacheManager {
  static const key = 'melosImageCache';
  static const Duration _cacheMaxAge = Duration(days: 7);
  static const int _maxNrOfCacheObjects = 200;

  static CustomCacheManager? _instance;

  factory CustomCacheManager() {
    _instance ??= CustomCacheManager._();
    return _instance!;
  }

  static CustomCacheManager get instance => CustomCacheManager();

  CustomCacheManager._()
      : super(
          Config(
            key,
            stalePeriod: _cacheMaxAge,
            maxNrOfCacheObjects: _maxNrOfCacheObjects,
            repo: JsonCacheInfoRepository(databaseName: key),
            fileService: HttpFileService(),
          ),
        );
}