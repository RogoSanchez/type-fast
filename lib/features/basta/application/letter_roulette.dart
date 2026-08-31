import 'dart:math';

/// Alfabeto jugable de la ruleta de Basta.
///
/// Son las 26 letras del alfabeto latino básico (A..Z) descartando las de
/// La **Ñ** queda fuera porque no pertenece al rango ASCII A..Z y apenas
/// inicia palabras en español. Se mantienen las 22 letras con las que el
/// stop/tutti frutti es jugable de verdad:

/// ```text
/// A B C D E F G H I J L M N O P Q R S T U V Z
/// ```
const String kRouletteAlphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

/// Margen (tiempo) desde que el host publica la semilla y el arranque real de
/// la animación: da margen al no-host para recibir la semilla por la red y que
/// AMBOS dispositivos empiecen a la mismo instante de servidor.
/// Margen que el host deja entre publicar la semilla y el arranque del giro:
/// da tiempo a que el no-host la reciba por la red y arranque a la vez (en el
/// mismo instante de servidor).
const Duration kRouletteSpinDelay = Duration(milliseconds: 600);

/// Margen para el arranque de la ronda tras fijar la letra (Basta).
/// El host publica `roundStartAt = serverTime + kRoundStartDelay` y programa
/// su ticker para ese instante; los no-host hacen lo mismo al ver el nodo.
///
/// 3000ms (1s por número) deja hueco visible para la cuenta atrás "3-2-1" que
/// muestra la pantalla de la ruleta mientras espera ese instante compartido:
/// así todos los dispositivos (host incluido) cambian a la pantalla de juego
/// en el MISMO instante de servidor, sin que el host la vea/arranque antes.
const Duration kRoundStartDelay = Duration(seconds: 3);

/// Duración de la animación del giro de la ruleta (idéntica en todos los
/// dispositivos, igual que la rotación final).
const Duration kRouletteSpinDuration = Duration(milliseconds: 3000);

/// Índice de la letra que aterriza bajo la flecha para una [seed] de tirada.
///
/// Función pura y determinista de la semilla: dado el MISMO [seed], todos los
/// dispositivos derivan la MISMA letra y la MISMA rotación final, por lo que
/// la animación de la ruleta es idéntica en todos (los shared por la red vía
/// `setBastaLetterSeed`).
int letterIndexFromSeed(int seed) => seed % kRouletteAlphabet.length;

/// Letra elegida para una [seed] (función determinista de la semilla).
String letterFromSeed(int seed) => kRouletteAlphabet[letterIndexFromSeed(seed)];

/// Rotación final (radianes) para que la letra de la [seed] aterrice bajo la
/// flecha superior. Incluye 4 vueltas completas + el desfase exacto de la
/// letra: idéntica en todos los dispositivos.
double landingRotationRadians(int seed) {
  final li = letterIndexFromSeed(seed);
  const anglePer = 2 * pi / kRouletteAlphabet.length;
  const turns = 4;
  // mid_i = i*anglePer + anglePer/2 - pi/2 (posición local de la letra).
  // Rotación R tal que letter_i quede en la parte de arriba:
  //   R ≡ -(i + 0.5) * anglePer  (mod 2π)
  return 2 * pi * turns - (li + 0.5) * anglePer;
}

/// Letra que queda bajo la flecha superior para una rotación arbitraria.
///
/// Es la inversa de [landingRotationRadians]: mientras la rueda gira, dice qué
/// letra se está mostrando en ese frame. Pura y determinista.
String letterAtRotation(double rotationRadians) {
  const anglePer = 2 * pi / kRouletteAlphabet.length;
  // El épsilon corrige el redondeo binario: en la rotación exacta de
  // aterrizaje el cálculo da un entero teórico, pero puede llegar como
  // `n - 1e-16` y el `floor` devolvería la letra ANTERIOR — un parpadeo de la
  // letra equivocada en el último frame del giro.
  const epsilon = 1e-9;
  final raw = (-rotationRadians / anglePer - 0.5 + epsilon).floor();
  final idx = ((raw % kRouletteAlphabet.length) + kRouletteAlphabet.length) %
      kRouletteAlphabet.length;
  return kRouletteAlphabet[idx];
}

/// Devuelve una letra aleatoria dentro de [kRouletteAlphabet] (siempre
/// mayúscula).
///
/// Función pura y sin dependencias de UI: la ruleta animada (presentación)
/// puede llamarla tantas veces como quiera sin estado compartido. [random]
/// permite inyectar una fuente determinista en tests.
String randomLetter([Random? random]) {
  final rng = random ?? Random();
  return kRouletteAlphabet[rng.nextInt(kRouletteAlphabet.length)];
}

/// Ruleta de letra del modo Basta (lógica de "girar").
///
/// [spin] genera la semilla y deriva la letra como función pura de esa
/// semilla ([letterFromSeed]): quien reciba la semilla (vía red) reproduce la
/// misma animación y aterriza en la misma letra. La presentación puede
/// sustituir esta clase por su variante animada sin tocar el controlador.
class LetterRoulette {
  LetterRoulette({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// Gira la ruleta: elige una semilla (>0) y la letra determinista asociada.
  ({String letter, int seed}) spin() {
    // Semilla > 0 para que el watcher del resto de dispositivos pueda
    // distinguir "aún no se tiró" (0) de "ya giró" (semilla válida).
    final seed = _random.nextInt(1 << 31) | 1;
    return (letter: letterFromSeed(seed), seed: seed);
  }
}
