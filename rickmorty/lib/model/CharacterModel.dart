import 'package:rickmorty/model/LocationPlanetModel.dart';

class CharacterModel {
  final int id;
  final String name;
  final String status;
  final String gender;
  final String species;
  final String image;
  final LocationPlanet location;

  CharacterModel({
    required this.status,
    required this.gender,
    required this.species,
    required this.id,
    required this.name,
    required this.location,
    required this.image,
  });

  factory CharacterModel.fromJson(Map<String, dynamic> json) {
    return CharacterModel(
      status: json['status'],
      gender: json['gender'],
      species: json['species'],
      id: json['id'],
      name: json['name'],
      image: json['image'],
      location: LocationPlanet.fromPartialJson(json['location']),
    );
  }
}
