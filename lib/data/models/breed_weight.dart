class BreedWeight {
  const BreedWeight({this.imperial, this.metric});

  final String? imperial;
  final String? metric;

  factory BreedWeight.fromJson(Map<String, dynamic> json) {
    return BreedWeight(
      imperial: json['imperial'] as String?,
      metric: json['metric'] as String?,
    );
  }
}
