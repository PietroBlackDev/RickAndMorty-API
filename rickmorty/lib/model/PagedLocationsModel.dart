import 'LocationPlanetModel.dart';
import 'pageinfoModel.dart';

class PagedLocationsResponse {
  final PageInfo info;
  final List<LocationPlanet> results;

  PagedLocationsResponse({required this.info, required this.results});

  factory PagedLocationsResponse.fromJson(Map<String, dynamic> json) {
    final resultsList = json['results'] as List<dynamic>;

    return PagedLocationsResponse(
      info: PageInfo.fromJson(json['info']),
      results:
          resultsList
              .map((e) => LocationPlanet.fromJson(e as Map<String, dynamic>))
              .toList(),
    );
  }
}
