import 'breed.dart';

class CatImage {
  const CatImage({
    required this.id,
    required this.url,
    this.width,
    this.height,
    required this.breeds,
  });

  final String id;
  final String url;
  final int? width;
  final int? height;
  final List<Breed> breeds;

  factory CatImage.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final url = json['url'];

    if (id is! String || url is! String) {
      throw const FormatException('Cat id or url is missing');
    }

    final rawBreeds = json['breeds'];

    final breeds = <Breed>[];

    if (rawBreeds != null) {
      if (rawBreeds is! List) {
        throw const FormatException('Breeds has invalid format');
      }

      for (final item in rawBreeds) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Breed item has invalid format');
        }

        breeds.add(Breed.fromJson(item));
      }
    }

    return CatImage(
      id: id,
      url: url,
      width: json['width'] as int?,
      height: json['height'] as int?,
      breeds: breeds,
    );
  }

  Breed? get primaryBreed {
    if (breeds.isEmpty) {
      return null;
    }

    return breeds.first;
  }
}
