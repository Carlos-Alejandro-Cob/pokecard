import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_bloc.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_state.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_event.dart';

import 'package:pokecard_dex/pokemon_cards/widgets/card_list_item.dart';

class CardsView extends StatelessWidget {

  const CardsView({super.key});



  @override

  Widget build(BuildContext context) {

    // TIPOS DISPONIBLES (Puedes obtener esto de la API, pero lo definimos fijo por ahora)

    const List<String> pokemonTypes = [

      'Fire',

      'Water',

      'Grass',

      'Electric',

      'Psychic',

      'Fighting',

      'Darkness',

      'Colorless',

    ];



    return Scaffold(

      appBar: AppBar(

        title: const Text('Pokémon TCG Dex'),

        backgroundColor: Colors.redAccent,

        bottom: PreferredSize(

          preferredSize: const Size.fromHeight(

            100.0,

          ), // Altura para la barra de búsqueda y filtros

          child: Padding(

            padding: const EdgeInsets.only(

              bottom: 8.0,

              left: 10.0,

              right: 10.0,

            ),

            child: Column(

              children: [

                // --- CAMPO DE BÚSQUEDA POR NOMBRE ---

                TextField(

                  decoration: const InputDecoration(

                    hintText: 'Buscar por nombre...',

                    prefixIcon: Icon(Icons.search),

                    filled: true,

                    fillColor: Colors.white,

                    border: OutlineInputBorder(

                      borderRadius: BorderRadius.all(Radius.circular(10)),

                    ),

                    contentPadding: EdgeInsets.symmetric(vertical: 0),

                  ),

                  onSubmitted: (query) {

                    // Disparar evento de búsqueda por nombre

                    context.read<PokemonCardBloc>().add(

                      CardsFetched(nameQuery: query, isNewSearch: true),

                    );

                  },

                ),

                const SizedBox(height: 8),



                // --- FILTRO POR TIPO ---

                SizedBox(

                  height: 40,

                  child: ListView.builder(

                    scrollDirection: Axis.horizontal,

                    itemCount:

                        pokemonTypes.length + 1, // +1 para el botón 'Todos'

                    itemBuilder: (context, index) {

                      final type = index == 0

                          ? 'Todos': pokemonTypes[index - 1];

                      final isSelected =

                          context

                              .read<PokemonCardBloc>()

                              .state

                              .currentTypeFilter ==

                          type;



                      return Padding(

                        padding: const EdgeInsets.symmetric(horizontal: 4.0),

                        child: ActionChip(

                          label: Text(type),

                          backgroundColor: isSelected

                              ? Colors.redAccent

                              : Colors.grey[200],

                          labelStyle: TextStyle(

                            color: isSelected ? Colors.white : Colors.black87,

                          ),

                          onPressed: () {

                            final filter = (type == 'Todos') ? null : type;

                            // Disparar evento de búsqueda por tipo

                            context.read<PokemonCardBloc>().add(

                              CardsFetched(

                                typeFilter: filter,

                                isNewSearch: true,

                              ),

                            );

                          },

                        ),

                      );

                    },

                  ),

                ),

              ],

            ),

          ),

        ),

      ),

      body: BlocBuilder<PokemonCardBloc, PokemonCardState>(

        builder: (context, state) {

          switch (state.status) {

            case PokemonCardStatus.failure:

              return const Center(

                child: Column(

                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [

                    Icon(Icons.error_outline, color: Colors.red, size: 48),

                    SizedBox(height: 16),

                    Text(

                      'Error al cargar las cartas. La API podría estar no disponible.',

                      textAlign: TextAlign.center,

                      style: TextStyle(fontSize: 16, color: Colors.red),

                    ),

                    SizedBox(height: 8),

                    Text(

                      'Por favor, inténtalo de nuevo más tarde.',

                      textAlign: TextAlign.center,

                      style: TextStyle(fontSize: 14, color: Colors.grey),

                    ),

                  ],

                ),

              );



            case PokemonCardStatus.initial:

            case PokemonCardStatus.loading:

              return const Center(child: CircularProgressIndicator());



            case PokemonCardStatus.success:

              if (state.cards.isEmpty) {

                return const Center(child: Text('No se encontraron cartas.'));

              }



              return ListView.builder(

                itemBuilder: (BuildContext context, int index) {

                  return CardListItem(card: state.cards[index]);

                },

                itemCount: state.cards.length,

                itemExtent:

                    170.0, // CRÍTICO! ItemExtent DEBE ser mayor que la altura real de la tarjeta

              );

          }

        },

      ),

    );

  }

}
