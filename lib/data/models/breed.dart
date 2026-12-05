import 'breed_weight.dart';

class Breed {
  const Breed({
    required this.id,
    required this.name,
    this.description,
    this.temperament,
    this.origin,
    this.lifeSpan,
    this.weight,
    this.wikipediaUrl,
  });

  final String id;
  final String name;
  final String? description;
  final String? temperament;
  final String? origin;
  final String? lifeSpan;
  final BreedWeight? weight;
  final String? wikipediaUrl;

  factory Breed.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];

    if (id is! String || name is! String) {
      throw const FormatException('Breed id or name is missing');
    }

    final rawWeight = json['weight'];

    return Breed(
      id: id,
      name: name,
      description: json['description'] as String?,
      temperament: json['temperament'] as String?,
      origin: json['origin'] as String?,
      lifeSpan: json['life_span'] as String?,
      weight: rawWeight is Map<String, dynamic>
          ? BreedWeight.fromJson(rawWeight)
          : null,
      wikipediaUrl: json['wikipedia_url'] as String?,
    );
  }
}
