import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';

class PokemonCardModel extends PokemonCard {
  const PokemonCardModel({
    required super.id,
    required super.name,
    required String imageUrl,
    super.hp,
    super.supertype,
    this.rarity,
    this.types,
  }) : super(imageUrl: imageUrl);

  @override
  final String? rarity;
  @override
  final List<String>? types;

  factory PokemonCardModel.fromJson(Map<String, dynamic> json) {
    return PokemonCardModel(
      id: json['id'] as String,
      name: json['name'] as String,
      imageUrl: (json['images'] as Map<String, dynamic>)['small'] as String,
      hp: json['hp'] as String?,
      supertype: json['supertype'] as String?,
      rarity: json['rarity'] as String?,
      types: (json['types'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'images': {'small': imageUrl},
    'hp': hp,
    'supertype': supertype,
    'rarity': rarity,
    'types': types,
  };

  PokemonCard toEntity() {
    return PokemonCard(
      id: id,
      name: name,
      imageUrl: imageUrl,
      hp: hp,
      supertype: supertype,
      rarity: rarity,
      types: types,
    );
  }
}
