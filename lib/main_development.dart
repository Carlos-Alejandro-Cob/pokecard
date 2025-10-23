import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_bloc.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_event.dart'; // Added missing import
import 'package:pokecard_dex/pokemon_cards/data/repositories/pokemon_card_repository_impl.dart';
import 'package:pokecard_dex/pokemon_cards/domain/repositories/pokemon_card_repository.dart';
import 'package:pokecard_dex/pokemon_cards/view/cards_view.dart'; // Crea una vista simple aquí

void main() {
  // Inyección de dependencias (DI)
  final Dio dio = Dio();
  final PokemonCardRepository repository = PokemonCardRepositoryImpl(dio: dio);

  runApp(App(repository: repository));
}

class App extends StatelessWidget {
  const App({super.key, required this.repository}) : super();

  final PokemonCardRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<PokemonCardRepository>.value(
      value: repository,
      child: BlocProvider(
        create: (context) =>
            PokemonCardBloc(repository)
              ..add(CardsFetched()), // Corrected invocation
        child: const MaterialApp(
          title: 'PokeDex Optimized',
          home: CardsView(), // Asegúrate de crear este widget
        ),
      ),
    );
  }
}
