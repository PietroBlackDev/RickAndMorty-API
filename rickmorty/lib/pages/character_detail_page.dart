import 'package:flutter/material.dart';
import 'package:rickmorty/model/CharacterModel.dart';
import 'package:rickmorty/pages/planets_detail_page.dart';

class CharacterDetailPage extends StatefulWidget {
  final CharacterModel character;

  const CharacterDetailPage({super.key, required this.character});

  @override
  State<CharacterDetailPage> createState() => _CharacterDetailPageState();
}

class _CharacterDetailPageState extends State<CharacterDetailPage> {
  @override
  Widget build(BuildContext context) {
    final character = widget.character;
    print(character.location.dimension);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Detalhes do Personagem #${character.id}',
          style: TextStyle(fontSize: 17),
        ),
      ),
      body: Column(
        children: [
          SizedBox(height: 30),
          Center(
            child: CircleAvatar(
              radius: 100,
              backgroundImage: NetworkImage(character.image),
            ),
          ),
          SizedBox(height: 20),
          Text(character.name),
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
                  children: [
                    Text('Status:'),
                    Text(character.status),
                    Icon(
                      character.status == "Alive"
                          ? Icons.check
                          : character.status == "unknown"
                          ? Icons.help
                          : Icons.close,
                      color: Colors.white,
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Genero:'),
                    Text(character.gender),
                    Icon(
                      character.gender == "Male"
                          ? Icons.male
                          : character.gender == "unknown"
                          ? Icons.help
                          : Icons.female,
                      color: Colors.white,
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Planeta:'),
                    Text(
                      character.location.name,
                      style: TextStyle(fontSize: 12),
                    ),
                    Icon(Icons.public, color: Colors.white),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Espécie:'),
                    Text(character.species),
                    Icon(
                      character.species == "Human"
                          ? Icons.man_outlined
                          : character.species == "Alien"
                          ? Icons.back_hand_sharp
                          : Icons.bug_report,
                      color: Colors.white,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) =>
                              PlanetsDetailPage(planets: character.location),
                    ),
                  );
                },
                child: Text('VER PLANETA'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
