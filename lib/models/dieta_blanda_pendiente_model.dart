/// Solicitud de dieta blanda pendiente, tal como la ve Secretaría
/// (GET /scl-api/v1/secretaria/dieta-blanda).
class DietaBlandaPendienteModel {
  final int id;
  final String nombre;
  final String clase;
  final String desde;
  final String hasta;
  final String nota;
  final String enviada;
  final int? adjuntoId;
  final String adjuntoNombre;

  DietaBlandaPendienteModel({
    required this.id,
    required this.nombre,
    required this.clase,
    required this.desde,
    required this.hasta,
    required this.nota,
    required this.enviada,
    required this.adjuntoId,
    required this.adjuntoNombre,
  });

  factory DietaBlandaPendienteModel.fromJson(Map<String, dynamic> json) {
    final adjunto = json['adjunto'];
    return DietaBlandaPendienteModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      nombre: json['nombre']?.toString() ?? '',
      clase: json['clase']?.toString() ?? '',
      desde: json['desde']?.toString() ?? '',
      hasta: json['hasta']?.toString() ?? '',
      nota: json['nota']?.toString() ?? '',
      enviada: json['enviada']?.toString() ?? '',
      adjuntoId: adjunto is Map ? int.tryParse(adjunto['id'].toString()) : null,
      adjuntoNombre: adjunto is Map ? adjunto['nombre']?.toString() ?? '' : '',
    );
  }

  /// Día o tramo en formato dd/MM/yyyy
  String get fechas {
    final d = _formato(desde);
    final h = _formato(hasta);
    return (h.isEmpty || h == d) ? d : '$d - $h';
  }

  static String _formato(String iso) {
    final p = iso.split('-');
    return p.length == 3 ? '${p[2]}/${p[1]}/${p[0]}' : iso;
  }
}
