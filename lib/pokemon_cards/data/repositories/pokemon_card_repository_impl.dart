import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart'; // Para 'compute'
import 'package:dio/dio.dart'; // Para hacer peticiones HTTP
import 'package:pokecard_dex/pokemon_cards/data/models/pokemon_card_model.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokecard_dex/pokemon_cards/domain/repositories/pokemon_card_repository.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Added for caching
import 'dart:developer' as developer; // Added for logging

// ----------------------------------------------------------------
// FUNCIÓN DE NIVEL SUPERIOR PARA EL ISOLATE (Mapeo de JSON)
// ----------------------------------------------------------------
List<PokemonCard> _mapJsonToCards(String jsonString) {
  // 1. Deserializa el JSON dentro del Isolate
  final Map<String, dynamic> jsonMap =
      json.decode(jsonString) as Map<String, dynamic>;

  // 2. Extrae la lista de cartas (la API usa la clave 'data')
  final List<dynamic> cardsJson = jsonMap['data'] as List<dynamic>;

  // 3. Mapea cada JSON a la entidad de Dominio
  return cardsJson
      .map(
        (cardJson) => PokemonCardModel.fromJson(
          cardJson as Map<String, dynamic>,
        ).toEntity(),
      )
      .toList();
}

// ... Continúa en la clase PokemonCardRepositoryImpl ...

class PokemonCardRepositoryImpl implements PokemonCardRepository {
  final Dio _dio;
  final String _baseUrl = 'https://api.pokemontcg.io/v2';
  static const String _cacheKey = 'pokemon_cards_cache'; // Cache key

  // Constructor que inicializa Dio y la API Key
  PokemonCardRepositoryImpl({Dio? dio}) : _dio = dio ?? Dio() {
    // 1. Inyección de la URL base
    _dio.options.baseUrl = _baseUrl;

    // 2. Inyección Segura de la API Key (desde flutter run --dart-define)
    const apiKey = String.fromEnvironment('POKEMON_TCG_API_KEY');
    if (apiKey.isEmpty) {
      developer.log('ERROR: POKEMON_TCG_API_KEY no encontrada. La aplicación usará límites por defecto.', name: 'Repo.Init');
    } else {
      _dio.options.headers['X-Api-Key'] = apiKey;
    }
  }

  @override
  Future<List<PokemonCard>> getCards({
    required int page,
    required int pageSize,
    String? nameQuery, // ¡Nuevo!
    String? typeFilter, // ¡Nuevo!
  }) async {
    // ... (Bloque try-catch y lógica de DioException)

    // --- Lógica de Construcción de Query (q=...) ---
    final List<String> queryParts = [];

    if (nameQuery != null && nameQuery.isNotEmpty) {
      // Búsqueda parcial por nombre
      queryParts.add('name:*$nameQuery*');
    }
    if (typeFilter != null && typeFilter.isNotEmpty) {
      // Filtrar por tipo (ej: types:Fire)
      queryParts.add('types:$typeFilter');
    }

    final String fullQuery = queryParts.join(' ');

    // 2. Definir parámetros
    final Map<String, dynamic> queryParameters = {
      'page': page,
      'pageSize': pageSize,
    };

    if (fullQuery.isNotEmpty) {
      queryParameters['q'] = fullQuery; // Añadir el filtro
    }

    try {
      final response = await _dio.get<String>(
        '/cards',
        queryParameters: queryParameters,
      );

      if (response.statusCode != 200 || response.data == null) {
        throw Exception(
          'Fallo al cargar cartas: Código ${response.statusCode}',
        );
      }

      // Save to cache on success
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, response.data!); // Save the JSON string

      return await compute(_mapJsonToCards, response.data!);
    } on DioException catch (e) {
      // Check for network or server errors
      if (e.type == DioExceptionType.connectionError ||
          e.error is SocketException ||
          (e.response?.statusCode == 504 || e.response?.statusCode == 429)) {
        // Try to load from cache
        final prefs = await SharedPreferences.getInstance();
        final cachedJson = prefs.getString(_cacheKey);

        if (cachedJson != null) {
          developer.log('DEBUG: Loading cards from cache due to API failure.', name: 'Repo.Cache');
          return await compute(_mapJsonToCards, cachedJson);
        } else {
          throw Exception('Error de conexión a Internet o API fallida y sin caché local.');
        }
      }
      throw Exception(
        'Fallo de la API: ${e.response?.statusCode ?? 'Desconocido'}',
      );
    } catch (e) {
      throw Exception('Error inesperado al obtener cartas: $e');
    }
  }
}
