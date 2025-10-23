import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart'; // Para 'compute'
import 'package:dio/dio.dart'; // Para hacer peticiones HTTP
import 'package:pokecard_dex/pokemon_cards/data/models/pokemon_card_model.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokecard_dex/pokemon_cards/domain/repositories/pokemon_card_repository.dart';
import 'dart:developer' as developer;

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

  // Constructor que inicializa Dio y la API Key
  PokemonCardRepositoryImpl({Dio? dio}) : _dio = dio ?? Dio() {
    // 1. Inyección de la URL base
    _dio.options.baseUrl = _baseUrl;

    // 2. Inyección Segura de la API Key (desde flutter run --dart-define)
    const apiKey = String.fromEnvironment('POKEMON_TCG_API_KEY');
    if (apiKey.isEmpty) {
      developer.log(
        'POKEMON_TCG_API_KEY no encontrada. La aplicación usará límites por defecto.',
        name: 'Repo.Init',
      );
    } else {
      _dio.options.headers['X-Api-Key'] = apiKey;
    }
  }

  @override
  Future<List<PokemonCard>> getCards({
    required int page,
    required int pageSize,
  }) async {
    try {
      final response = await _dio.get<String>(
        // Usamos String para pasar el JSON al Isolate
        '/cards',
        queryParameters: {'page': page, 'pageSize': pageSize},
      );

      // Manejo de códigos HTTP no exitosos
      if (response.statusCode != 200 || response.data == null) {
        throw Exception(
          'Fallo al cargar cartas: Código ${response.statusCode}',
        );
      }

      // --------------------------------------------------------
      // CRÍTICO: USAR COMPUTE PARA PROCESAR JSON EN UN ISOLATE
      // --------------------------------------------------------
      return await compute(_mapJsonToCards, response.data!);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.error is SocketException) {
        throw Exception(
          'Error de conexión a Internet. Por favor, verifique su conexión.',
        );
      }
      throw Exception(
        'Fallo de la API: ${e.response?.statusCode ?? 'Desconocido'}',
      );
    } catch (e) {
      throw Exception('Error inesperado al obtener cartas: $e');
    }
  }
}
