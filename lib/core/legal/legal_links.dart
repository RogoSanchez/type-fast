/// URLs de páginas legales alojadas en Firebase Hosting del proyecto
/// (`type-fast-rogo`), fuera de la app: se pueden actualizar reemplazando el
/// HTML en `public/` y corriendo `firebase deploy --only hosting`, sin
/// publicar una nueva versión de la app.
class LegalLinks {
  const LegalLinks._();

  static const String kTermsUrl = 'https://type-fast-rogo.web.app/terms.html';
  static const String kPrivacyUrl =
      'https://type-fast-rogo.web.app/privacy.html';
}
