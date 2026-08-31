/// Resultado de ordenar [items] con un desempate: la lista ordenada y si el
/// primer puesto quedó empatado con el segundo tras aplicar todos los
/// criterios del [Comparator].
class RankResult<T> {
  const RankResult({required this.ranked, required this.isDraw});

  final List<T> ranked;
  final bool isDraw;
}

/// Ordena [items] con [comparator] y detecta un empate real en el primer
/// puesto: `comparator(ranked[0], ranked[1]) == 0` significa que, tras
/// agotar todos los criterios de desempate que ya trae [comparator], los dos
/// primeros siguen exactamente igualados.
RankResult<T> rankWithTiebreak<T>(List<T> items, Comparator<T> comparator) {
  final ranked = [...items]..sort(comparator);
  final isDraw = ranked.length > 1 && comparator(ranked[0], ranked[1]) == 0;
  return RankResult(ranked: ranked, isDraw: isDraw);
}
