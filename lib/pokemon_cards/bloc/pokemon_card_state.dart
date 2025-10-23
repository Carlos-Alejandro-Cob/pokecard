import 'package:equatable/equatable.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';

enum PokemonCardStatus { initial, loading, success, failure }

class PokemonCardState extends Equatable {
  const PokemonCardState({
    this.status = PokemonCardStatus.initial,
    this.cards = const <PokemonCard>[],
    this.hasReachedMax = false,
    this.page = 1,
    this.currentNameQuery, // Almacena el filtro activo
    this.currentTypeFilter, // Almacena el filtro activo
  });

  final PokemonCardStatus status;
  final List<PokemonCard> cards;
  final bool hasReachedMax;
  final int page;
  final String? currentNameQuery;
  final String? currentTypeFilter;

  PokemonCardState copyWith({
    PokemonCardStatus? status,
    List<PokemonCard>? cards,
    bool? hasReachedMax,
    int? page,
    String? currentNameQuery,
    String? currentTypeFilter,
  }) {
    return PokemonCardState(
      status: status ?? this.status,
      cards: cards ?? this.cards,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      page: page ?? this.page,
      currentNameQuery: currentNameQuery ?? this.currentNameQuery,
      currentTypeFilter: currentTypeFilter ?? this.currentTypeFilter,
    );
  }

  @override
  List<Object?> get props => [
    status,
    cards,
    hasReachedMax,
    page,
    currentNameQuery,
    currentTypeFilter,
  ];
}
