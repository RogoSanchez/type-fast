import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/translation_dictionary.dart';

/// Categorías disponibles en el diccionario para una dirección de traducción.
///
/// Único punto de carga: antes `create_room_screen` y `lan_create_screen`
/// instanciaban `TranslationDictionary()` a mano, saltándose la inyección de
/// dependencias (y por tanto imposibles de sustituir en tests).
///
/// Un diccionario que no se puede leer devuelve lista vacía: el editor muestra
/// "cargando categorías" en vez de romperse.
final dictionaryCategoriesProvider =
    FutureProvider.family<List<String>, TranslationDirection>(
  (ref, direction) async {
    try {
      return await ref.read(translationDictionaryProvider).categoryNames(direction);
    } catch (_) {
      return const [];
    }
  },
);
