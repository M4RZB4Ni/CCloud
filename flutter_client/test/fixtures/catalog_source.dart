import 'package:ccloud_client/features/catalog/data/datasources/catalog_data_source.dart';
import 'package:ccloud_client/features/catalog/data/dtos/catalog_item_dto.dart';

const syntheticMovie = {'id': 'm1', 'title': ' Paper Moons ', 'kind': 'movie'};
const syntheticSeries = {'id': 's1', 'title': 'Orbit Nine', 'kind': 'series'};

class FixtureCatalogSource implements CatalogDataSource {
  FixtureCatalogSource(this.read);

  final Future<List<Object?>> Function() read;
  int calls = 0;

  @override
  Future<List<CatalogItemDto>> load() async {
    calls++;
    return (await read()).map(CatalogItemDto.fromJson).toList();
  }
}
