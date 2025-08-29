import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:rickmorty/model/CharacterModel.dart';
import 'package:rickmorty/model/PagedCharactersModel.dart';
import 'package:rickmorty/pages/character_detail_page.dart';
import 'package:rickmorty/pages/planets_home_page.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // Estado
  final List<CharacterModel> listaCharacter = [];
  int _currentPage = 1;
  int? _totalPages;
  bool _loading = false;
  String? _error;

  // Rede
  late final Dio _dio;
  CancelToken?
  _cancelToken; //O CancelToken serve para cancelar requisições HTTP em andamento

  @override
  void initState() {
    super.initState();
    // Configura o Dio uma vez
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://rickandmortyapi.com/api',
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 30),
        // Permite tratar 404, etc. sem lançar erro automático
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    _loadFirstPage();
  }

  @override
  void dispose() {
    _cancelToken?.cancel(
      'Dispose',
    ); //garante que qualquer requisição em andamento seja cancelada quando o widget for destruído.
    super.dispose();
  }

  Future<void> _loadFirstPage() async {
    await _fetchPage(1);
  }

  Future<void> _fetchPage(int page) async {
    if (_loading || page < 1) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Cancela eventual requisição anterior
      _cancelToken?.cancel('Troca de página');
      _cancelToken = CancelToken();

      final response = await _dio.get(
        '/character',
        queryParameters: {'page': page},
        cancelToken: _cancelToken,
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final parsed = PagedCharactersResponse.fromJson(data);

        setState(() {
          listaCharacter.clear();
          listaCharacter.addAll(parsed.results);
          _currentPage = page;
          _totalPages = parsed.info.pages;
          _loading = false;
        });
      } else if (response.statusCode == 404) {
        // Página inválida para o contexto atual
        setState(() {
          listaCharacter.clear();
          _loading = false;
          _error = 'Nenhum resultado para a página $page (404).';
        });
      } else {
        setState(() {
          _loading = false;
          _error = 'Erro ao buscar personagens: ${response.statusCode}.';
        });
      }
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        // Apenas ignorar se foi cancelada por troca de página
        return;
      }
      setState(() {
        _loading = false;
        _error = e.message ?? 'Falha de rede';
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Erro inesperado: $e';
      });
    }
  }

  Future<void> _onRefresh() async {
    await _fetchPage(_currentPage);
  }

  //getters booleanos em Dart
  //usados para verificar se há uma página anterior ou próxima em uma navegação paginada
  bool get _hasPrev => _currentPage > 1;
  bool get _hasNext => _totalPages != null && _currentPage < _totalPages!;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Personagens'),
        backgroundColor: Colors.black,
        actions: [
          Padding(
            padding: const EdgeInsets.all(5.0),
            child: IconButton(
              icon: const Icon(Icons.public, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PlanetsHomePage()),
                );
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.black,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _totalPages == null
                          ? 'Carregando...'
                          : 'Página $_currentPage de $_totalPages',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (_loading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),
          ),

          // Lista caso der erro
          Expanded(
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child:
                  _error != null
                      ? ListView(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text(
                                  _error!,
                                  style: const TextStyle(color: Colors.white),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: () => _fetchPage(_currentPage),
                                  child: const Text('Tentar novamente'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                      : ListView.builder(
                        itemCount: listaCharacter.length,
                        itemBuilder: (context, index) {
                          final c = listaCharacter[index];
                          var icone = Icons.person;

                          if (c.gender == 'Male') {
                            icone = Icons.male;
                          } else {
                            icone = Icons.female;
                          }

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.purpleAccent.withOpacity(0.6),
                                  blurRadius: 8,
                                  spreadRadius: 5,
                                ),
                              ],
                              gradient: const LinearGradient(
                                colors: [
                                  Colors.black,
                                  Colors.deepPurple,
                                  Colors.blueGrey,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: ListTile(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) =>
                                            CharacterDetailPage(character: c),
                                  ),
                                );
                              },
                              textColor: Colors.white,
                              leading: CircleAvatar(
                                radius: 25,
                                backgroundImage: NetworkImage(c.image),
                              ),
                              tileColor: Colors.indigo,
                              title: Text(
                                c.name,
                                style: const TextStyle(
                                  color: Colors.greenAccent,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(c.species),
                              trailing: Icon(
                                icone,
                                color: Colors.white70,
                                size: 16,
                              ),
                            ),
                          );
                        },
                      ),
            ),
          ),

          // Botões de paginação
          SafeArea(
            top: false,
            child: Container(
              color: Colors.black,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Anterior'),
                        onPressed:
                            (_loading || !_hasPrev)
                                ? null
                                : () => _fetchPage(_currentPage - 1),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Próxima'),
                        onPressed:
                            (_loading || !_hasNext)
                                ? null
                                : () => _fetchPage(_currentPage + 1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
