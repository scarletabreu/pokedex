
import '../../domain/entities/pokemon.dart';
import '../../domain/entities/pokemon_type.dart';
import '../models/pokemon_dto.dart';
import '../../../../core/database/daos/pokemon_dao.dart';

class PokemonMapper {
  const PokemonMapper._();

  /// Convierte un DTO recibido desde GraphQL
  /// en una entidad del dominio.
  static Pokemon toDomain(PokemonDto dto) {
    return Pokemon(
      id: dto.id,
      name: dto.name,
      imageUrl: dto.imageUrl,
      types: dto.types
          .map((type) => PokemonType(name: type.name))
          .toList(growable: false),
    );
  }

  /// Convierte un registro de Drift
  /// en una entidad del dominio.
  static Pokemon fromLocal(PokemonCatalogRecord record) {
    return Pokemon(
      id: record.pokemon.id,
      name: record.pokemon.name,
      imageUrl: record.imageUrl,
      types: record.types
          .map((type) => PokemonType(name: type))
          .toList(growable: false),
    );
  }
}
