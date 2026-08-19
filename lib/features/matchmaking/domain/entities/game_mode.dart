enum GameMode {
  duel,
  sprint,
  basta;

  String get name => switch (this) {
        GameMode.duel => 'duel',
        GameMode.sprint => 'sprint',
        GameMode.basta => 'basta',
      };

  int get defaultDuration => switch (this) {
        GameMode.duel => 20,
        GameMode.sprint => 60,
        GameMode.basta => 60,
      };

  static GameMode fromName(String? value) => switch (value) {
        'duel' => GameMode.duel,
        'basta' => GameMode.basta,
        _ => GameMode.sprint,
      };
}