import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';

class CardDetailView extends StatelessWidget {
  const CardDetailView({required this.card, super.key});

  final PokemonCard card;

  // Helper function to get color for card type
  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'fire':
        return Colors.red;
      case 'water':
        return Colors.blue;
      case 'grass':
        return Colors.green;
      case 'lightning':
        return Colors.yellow;
      case 'psychic':
        return Colors.purple;
      case 'fighting':
        return Colors.orange;
      case 'darkness':
        return Colors.brown;
      case 'metal':
        return Colors.grey;
      case 'dragon':
        return Colors.indigo;
      case 'fairy':
        return Colors.pinkAccent;
      case 'colorless':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(card.name)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Mitad superior: Imagen ampliada
            SizedBox(
              height:
                  MediaQuery.of(context).size.height *
                  0.5, // Fixed height for image section
              width: double.infinity,
              child: CachedNetworkImage(
                imageUrl: card.imageUrl,
                fit: BoxFit.contain,
                placeholder: (context, url) =>
                    const Center(child: CircularProgressIndicator()),
                errorWidget: (context, url, error) =>
                    const Icon(Icons.error, size: 50),
              ),
            ),
            // Mitad inferior: Metadatos
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.name,
                    style: const TextStyle(
                      fontSize: 28, // Prominent name
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (card.rarity != null)
                    Text(
                      'Rarity: ${card.rarity}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  const SizedBox(height: 8),
                  if (card.hp != null)
                    Text(
                      'HP: ${card.hp}',
                      style: const TextStyle(fontSize: 18),
                    ),
                  const SizedBox(height: 4),
                  if (card.supertype != null)
                    Text(
                      'Supertype: ${card.supertype}',
                      style: const TextStyle(fontSize: 18),
                    ),
                  const SizedBox(height: 8),
                  if (card.types != null && card.types!.isNotEmpty)
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 4.0,
                      children: card.types!
                          .map(
                            (type) => Chip(
                              label: Text(type),
                              backgroundColor: _getTypeColor(type),
                              labelStyle: const TextStyle(color: Colors.white),
                            ),
                          )
                          .toList(),
                    ),
                  // Puedes añadir más detalles aquí
                ],
              ),
            ), // Closing Padding
          ], // Closing children list of main Column
        ), // Closing main Column
      ), // Closing SingleChildScrollView
    );
  }
}
