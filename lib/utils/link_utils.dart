/// Enlace listo para enviar, con https:// si no lleva protocolo.
/// Devuelve vacío si no se ha escrito nada y null si no es válido.
String? normalizeLink(String text) {
  final String typed = text.trim();
  if (typed.isEmpty) return "";
  final String url =
      typed.startsWith(RegExp(r'https?://', caseSensitive: false))
          ? typed
          : "https://$typed";
  final Uri? uri = Uri.tryParse(url);
  final bool valid = !typed.contains(RegExp(r'\s')) &&
      uri != null &&
      uri.host.contains('.');
  return valid ? url : null;
}
