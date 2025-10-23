import 'package:equatable/equatable.dart';

abstract class PokemonCardEvent extends Equatable {
  const PokemonCardEvent();

  @override
  List<Object?> get props => [];
}

class CardsFetched extends PokemonCardEvent {

  const CardsFetched({

    this.nameQuery,   // Nuevo: Query de búsqueda por nombre

    this.typeFilter,  // Nuevo: Filtro por tipo

    this.isNewSearch = false, // Indica si es una nueva búsqueda (resetea la lista)

  });



  final String? nameQuery;

  final String? typeFilter;

  final bool isNewSearch;



  @override

  List<Object?> get props => [nameQuery, typeFilter, isNewSearch];

}
