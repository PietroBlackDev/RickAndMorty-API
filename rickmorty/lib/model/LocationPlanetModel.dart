class LocationPlanet {
  final int id;
  final String name;
  final String type;
  final String dimension;
  final List<String> residents;

  const LocationPlanet({
    required this.id,
    required this.name,
    required this.type,
    required this.dimension,
    this.residents = const [],
  });

  factory LocationPlanet.fromJson(Map<String, dynamic> json) {
    final rawResidents = json['residents'];
    return LocationPlanet(
      id:
          (json['id'] is int)
              ? json['id'] as int
              : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] as String?) ?? 'Desconhecido',
      type: (json['type'] as String?) ?? '',
      dimension: (json['dimension'] as String?) ?? '',
      residents:
          rawResidents is List
              ? rawResidents.map((e) => e.toString()).toList()
              : const <String>[],
    );
  }

  factory LocationPlanet.fromPartialJson(Map<String, dynamic> json) {
    return LocationPlanet(
      id: 0,
      name: json['name'] ?? 'Desconhecido',
      type: '',
      dimension: '',
      residents: [],
    );
  }
}
