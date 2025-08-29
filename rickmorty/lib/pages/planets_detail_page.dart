import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:rickmorty/model/CharacterModel.dart';
import 'package:rickmorty/model/LocationPlanetModel.dart';
import 'package:rickmorty/pages/character_detail_page.dart';

class PlanetsDetailPage extends StatefulWidget {
  final LocationPlanet planets;
  const PlanetsDetailPage({super.key, required this.planets});

  @override
  State<PlanetsDetailPage> createState() => _PlanetsDetailPageState();
}

class _PlanetsDetailPageState extends State<PlanetsDetailPage> {
  late Future<List<CharacterModel>> futureResidents;
  late LocationPlanet updatedPlanet;

  @override
  void initState() {
    super.initState();
    futureResidents = buscaCharacters(widget.planets.residents);

    updatedPlanet = widget.planets;

    if (widget.planets.type.isEmpty ||
        widget.planets.dimension.isEmpty ||
        widget.planets.residents.isEmpty) {
      buscaDadosLocation(widget.planets.name).then((planet) {
        setState(() {
          updatedPlanet = planet;
          futureResidents = buscaCharacters(planet.residents);
        });
      });
    } else {
      futureResidents = buscaCharacters(widget.planets.residents);
    }
  }

  Future<LocationPlanet> buscaDadosLocation(String locationName) async {
    final dio = Dio();
    try {
      final response = await dio.get(
        'https://rickandmortyapi.com/api/location',
      );
      final results = response.data['results'] as List;

      final locationData = results.firstWhere(
        (loc) => loc['name'] == locationName,
        orElse: () => {},
      );

      if (locationData.isNotEmpty) {
        return LocationPlanet.fromJson(locationData);
      }
    } catch (e) {
      print('Erro ao buscar localização completa: $e');
    }

    return widget.planets; // Retorna o original se não encontrar
  }

  Future<List<CharacterModel>> buscaCharacters(List<String> urls) async {
    final dio = Dio();

    try {
      final responses = await Future.wait(
        urls.map((url) async {
          final response = await dio.get(url);
          return CharacterModel.fromJson(response.data);
        }),
      );

      return responses;
    } catch (e) {
      print('Erro ao buscar personagens: $e');
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final planets = updatedPlanet;
    print(planets.id);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Detalhes do mundo #${planets.id}',
          style: TextStyle(fontSize: 17),
        ),
      ),
      body: Column(
        children: [
          SizedBox(height: 10),
          Center(
            child: CircleAvatar(
              radius: 90,
              child: Icon(Icons.public, size: 175),
            ),
          ),
          SizedBox(height: 20),
          Text(planets.name),
          SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              spacing: 20,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Text('Tipo:'), Text(planets.type)],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Text('Dimensão:'), Text(planets.dimension)],
                ),
                SizedBox(height: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'RESIDENTES:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<CharacterModel>>(
              future: futureResidents,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return const Center(
                    child: Text('Erro ao carregar residentes'),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('Nenhum residente encontrado'),
                  );
                }

                final residents = snapshot.data!;
                return GridView.builder(
                  itemCount: residents.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.1,
                  ),
                  itemBuilder: (context, index) {
                    final character = residents[index];
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) =>
                                    CharacterDetailPage(character: character),
                          ),
                        );
                      },
                      child: Card(
                        child: Column(
                          children: [
                            SizedBox(height: 10),
                            Image.network(
                              character.image,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                            const SizedBox(height: 8),
                            Text(character.name, textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
