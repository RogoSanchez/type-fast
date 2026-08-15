enum GameMode {
  duel,
  sprint;

  String get name => switch (this) {
        GameMode.duel => 'duel',
        GameMode.sprint => 'sprint',
      };

  int get defaultDuration => switch (this) {
        GameMode.duel => 20,
        GameMode.sprint => 60,
      };

  static GameMode fromName(String? value) =>
      value == 'duel' ? GameMode.duel : GameMode.sprint;
}