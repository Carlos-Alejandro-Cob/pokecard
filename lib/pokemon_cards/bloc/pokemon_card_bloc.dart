import 'package:bloc/bloc.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_event.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_state.dart';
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
    // 1. SI YA SE ALCANZÓ EL MÁXIMO, SALIR
    if (state.hasReachedMax) return;

    // 2. LÓGICA DE RESTRICCIÓN: Solo permitir la primera página (page: 1)
    if (state.page > 1 && state.status == PokemonCardStatus.success) {
      // Si ya cargamos la página 1 exitosamente, forzamos el límite y salimos.
      emit(state.copyWith(hasReachedMax: true));
      return;
    }

    try {
      // 1. Iniciar la carga (solo si no es el estado de éxito y no está ya cargando)
      if (state.status == PokemonCardStatus.initial) {
        emit(state.copyWith(status: PokemonCardStatus.loading));
      }

      // 2. Obtener las cartas de la página 1
      final cards = await _pokemonCardRepository.getCards(
        page: state.page,
        pageSize: 250, // Ajustamos a 250, el límite por página de la API
      );

      // 3. Manejar la respuesta
      emit(
        state.copyWith(
          status: PokemonCardStatus.success,
          cards: List.of(state.cards)
            ..addAll(cards), // Agregar a la lista existente
          hasReachedMax: true, // <-- FUERZA EL LÍMITE TRAS LA PÁGINA 1
          page: state.page + 1, // Preparar la siguiente página
        ),
      );
    } catch (e, st) {
      // Changed for debugging
      developer.log(
        'Error fetching cards',
        error: e,
        stackTrace: st,
      ); // Changed for debugging
      emit(state.copyWith(status: PokemonCardStatus.failure));
    }
  }
}
