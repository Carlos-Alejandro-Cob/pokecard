import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_bloc.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_state.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_event.dart';

import 'package:pokecard_dex/pokemon_cards/widgets/bottom_loader.dart';
import 'package:pokecard_dex/pokemon_cards/widgets/card_list_item.dart';

class CardsView extends StatefulWidget {
  const CardsView({super.key});

  @override
  State<CardsView> createState() => _CardsViewState();
}

class _CardsViewState extends State<CardsView> {
  final _scrollController = ScrollController();
  final double _scrollThreshold = 0.9;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokémon TCG Dex (Optimizado)'),
        backgroundColor: Colors.redAccent,
      ),
      body: BlocBuilder<PokemonCardBloc, PokemonCardState>(
        builder: (context, state) {
          switch (state.status) {
            case PokemonCardStatus.failure:
              return const Center(child: Text('Error al cargar las cartas.'));

            case PokemonCardStatus.initial:
            case PokemonCardStatus.loading:
              return const Center(child: CircularProgressIndicator());

            case PokemonCardStatus.success:
              if (state.cards.isEmpty) {
                return const Center(child: Text('No se encontraron cartas.'));
              }

              return ListView.builder(
                itemBuilder: (BuildContext context, int index) {
                  return index >= state.cards.length
                      ? const BottomLoader()
                      : CardListItem(card: state.cards[index]);
                },
                itemCount: state.hasReachedMax
                    ? state.cards.length
                    : state.cards.length + 1,
                controller: _scrollController,

                itemExtent: 75.0,
              );
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (currentScroll >= (maxScroll * _scrollThreshold)) {
      context.read<PokemonCardBloc>().add(CardsFetched());
    }
  }
}
