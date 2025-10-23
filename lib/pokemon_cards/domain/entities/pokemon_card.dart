import 'package:equatable/equatable.dart';

class PokemonCard extends Equatable {
  const PokemonCard({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.hp,
    this.supertype,
    this.rarity,
    this.types,
  });

  final String id;
  final String name;
  final String imageUrl;
  final String? hp;
  final String? supertype;
  final String? rarity;
  final List<String>? types;

  @override
  List<Object?> get props => [id, name, imageUrl, hp, supertype, rarity, types];
}
