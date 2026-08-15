/// Visibilidad de una sala: pública (aparece en el listado y tiene código)
/// o privada (solo se puede entrar con el código de 4 caracteres).
enum RoomVisibility {
  public,
  private;

  String get name => switch (this) {
        RoomVisibility.public => 'public',
        RoomVisibility.private => 'private',
      };

  static RoomVisibility fromName(String? value) =>
      value == 'private' ? RoomVisibility.private : RoomVisibility.public;
}
