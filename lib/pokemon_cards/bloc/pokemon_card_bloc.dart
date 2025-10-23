import 'package:bloc/bloc.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_event.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_state.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart'; // Explicitly added
import 'package:pokecard_dex/pokemon_cards/domain/repositories/pokemon_card_repository.dart';
import 'package:rxdart/rxdart.dart';
import 'dart:developer' as developer;

class PokemonCardBloc extends Bloc<PokemonCardEvent, PokemonCardState> {
  PokemonCardBloc(this._pokemonCardRepository)
    : super(const PokemonCardState()) {
    on<CardsFetched>(_onCardsFetched, transformer: droppable());
  }

  final PokemonCardRepository _pokemonCardRepository;

  EventTransformer<CardsFetched> droppable() {
    return (events, mapper) {
      return events
          .throttleTime(const Duration(milliseconds: 100))
          .switchMap(mapper);
    };
  }

  Future<void> _onCardsFetched(

    CardsFetched event,

    Emitter<PokemonCardState> emit,

  ) async {

    // 1. Determinar Paginación y Reseteo

    final isNewSearch = event.isNewSearch;

    final int pageToLoad = isNewSearch ? 1 : state.page; // Always load page 1 for new search

    final currentCards = isNewSearch ? <PokemonCard>[] : state.cards;

  

    // If it's not a new search and we've reached max, return

    if (state.hasReachedMax && !isNewSearch) return;

  

    // If it's a new search, use the filters from the event.

    // If it's not a new search (i.e., a subsequent page load for the same search), use the filters saved in the state.

    final name = isNewSearch ? event.nameQuery : state.currentNameQuery;

    final type = isNewSearch ? event.typeFilter : state.currentTypeFilter;

  

    try {

      // Emitir estado de carga y el reset de la lista

      if (pageToLoad == 1) { // If it's the first page (initial or search)

        emit(state.copyWith(status: PokemonCardStatus.loading, cards: []));

      } else {

        emit(state.copyWith(status: PokemonCardStatus.loading));

      }

  

      // 2. Llamada al Repositorio con los filtros

      final newCards = await _pokemonCardRepository.getCards(

        page: pageToLoad,

        pageSize: 50, 

        nameQuery: name,   // Pasar filtro de nombre

        typeFilter: type,    // Pasar filtro de tipo

      );

  

      // 3. Emitir el nuevo estado

      emit(

        state.copyWith(

          status: PokemonCardStatus.success,

          cards: List.of(currentCards)..addAll(newCards),

          hasReachedMax: newCards.isEmpty, // If the API returns an empty list, we've reached the max

          page: pageToLoad + 1,

          // CRÍTICO: Guardar el filtro en el estado para el siguiente scroll

          currentNameQuery: name,

          currentTypeFilter: type,

        ),

      );

  

    } catch (e, st) {

      developer.log('Error fetching cards', error: e, stackTrace: st);

      emit(state.copyWith(status: PokemonCardStatus.failure));

    }

  }
}
