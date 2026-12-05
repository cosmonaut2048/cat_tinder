import '../../core/errors/app_exception.dart';
import '../../core/network/api_client.dart';
import '../models/breed.dart';
import '../models/cat_image.dart';

class CatRepository {
  CatRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<CatImage> fetchRandomCat() async {
    final data = await _apiClient.getJson(
      '/images/search',
      queryParameters: {'has_breeds': '1'},
    );

    if (data is! List || data.isEmpty) {
      throw const AppException(
        AppErrorType.emptyResponse,
        'Сервер не вернул кота',
      );
    }

    final firstItem = data.first;

    if (firstItem is! Map<String, dynamic>) {
      throw const AppException(
        AppErrorType.invalidResponse,
        'Данные кота имеют неверный формат',
      );
    }

    try {
      return CatImage.fromJson(firstItem);
    } on FormatException {
      throw const AppException(
        AppErrorType.invalidResponse,
        'Не удалось обработать данные кота',
      );
    }
  }

  Future<List<Breed>> fetchBreeds() async {
    final data = await _apiClient.getJson('/breeds');

    if (data is! List) {
      throw const AppException(
        AppErrorType.invalidResponse,
        'Список пород имеет неверный формат',
      );
    }

    if (data.isEmpty) {
      throw const AppException(AppErrorType.emptyResponse, 'Список пород пуст');
    }

    try {
      return data.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid breed item');
        }

        return Breed.fromJson(item);
      }).toList();
    } on FormatException {
      throw const AppException(
        AppErrorType.invalidResponse,
        'Не удалось обработать список пород',
      );
    }
  }
}
