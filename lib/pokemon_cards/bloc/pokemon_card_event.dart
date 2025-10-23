import 'package:equatable/equatable.dart';

abstract class PokemonCardEvent extends Equatable {
  const PokemonCardEvent();

  @override
  List<Object> get props => [];
}

class CardsFetched extends PokemonCardEvent {}
