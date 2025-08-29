import 'CharacterModel.dart';
import 'pageinfoModel.dart';

class PagedCharactersResponse {
  final PageInfo info;
  final List<CharacterModel> results;

  PagedCharactersResponse({required this.info, required this.results});

  factory PagedCharactersResponse.fromJson(Map<String, dynamic> json) {
    final resultsList = json['results'] as List<dynamic>;

    return PagedCharactersResponse(
      info: PageInfo.fromJson(json['info']),
      results:
          resultsList
              .map((e) => CharacterModel.fromJson(e as Map<String, dynamic>))
              .toList(),
    );
  }
}
