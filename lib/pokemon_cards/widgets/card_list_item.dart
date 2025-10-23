import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokecard_dex/pokemon_cards/view/card_detail_view.dart';

class CardListItem extends StatelessWidget {
  const CardListItem({required this.card, super.key});

  final PokemonCard card;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CardDetailView(card: card)),
        );
      },
      child: Card(
        elevation: 4.0,
        // Aumentamos el margen vertical para separar más las cartas
        margin: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),

        child: Padding(
          padding: const EdgeInsets.all(16.0), // Aumentado el padding interno
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- 1. IMAGEN DE LA CARTA (Aumentamos altura) ---
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: CachedNetworkImage(
                  imageUrl: card.imageUrl,
                  width: 80, // Mantener un buen ancho para que se vea bien
                  height: 140, // ¡Aumentado! (ej: de 120 a 140)
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const SizedBox(
                    width: 80, height: 140, child: Center(child: CircularProgressIndicator(strokeWidth: 2))), // Updated height
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.broken_image, size: 50),
                ),
              ),
              const SizedBox(width: 20), // Aumentamos la separación horizontal
              // --- 2. DETALLES PRINCIPALES (Con más espacio vertical) ---
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment
                      .center, // Centra verticalmente el contenido
                  children: [
                    // Nombre y HP
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          // Added Expanded back
                          child: Text(
                            card.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow
                                .ellipsis, // CRÍTICO: Trunca texto largo
                          ),
                        ),
                        const SizedBox(
                          width: 8,
                        ), // Pequeño espacio de separación
                        // Badge de HP
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            'HP: ${card.hp ?? 'N/A'}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12), // Más espacio
                    // Tipo
                    Text(
                      'Tipo: ${card.supertype ?? 'Básico'}',
                      style: const TextStyle(
                        fontSize: 16.0,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 10), // Más espacio
                    // Rareza
                    if (card.rarity != null)
                      Text(
                        'Rareza: ${card.rarity ?? 'Común'}',
                        style: const TextStyle(
                          fontSize: 16.0,
                          color: Colors.black54,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
