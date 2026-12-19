/// Solicitud de dieta blanda de una familia (GET /diningblanda).
/// Estados: pendiente, confirmada, retirada (la confirmó el colegio y luego se retiró) y rechazada.
class SolicitudDietaBlandaModel {
  final int id;
  final String nombre;
  final String desde;
  final String hasta;
  final String nota;
  final String estado;
  final int dias;
  final int total;
  final String motivo;

  SolicitudDietaBlandaModel({
    required this.id,
    required this.nombre,
    required this.desde,
    required this.hasta,
    required this.nota,
    required this.estado,
    required this.dias,
    required this.total,
    required this.motivo,
  });

  factory SolicitudDietaBlandaModel.fromJson(Map<String, dynamic> json) {
    return SolicitudDietaBlandaModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      nombre: json['nombre']?.toString() ?? '',
      desde: json['desde']?.toString() ?? '',
      hasta: json['hasta']?.toString() ?? '',
      nota: json['nota']?.toString() ?? '',
      estado: json['estado']?.toString() ?? '',
      dias: int.tryParse(json['dias']?.toString() ?? '') ?? 0,
      total: int.tryParse(json['total']?.toString() ?? '') ?? 0,
      motivo: json['motivo']?.toString() ?? '',
    );
  }
}
