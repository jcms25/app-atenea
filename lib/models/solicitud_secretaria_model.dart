/// Solicitud de servicio pendiente, tal como la ve Secretaría
/// (GET /scl-api/v1/secretaria/solicitudes). El IBAN llega enmascarado.
class SolicitudSecretariaModel {
  final int id;
  final String alumno;
  final String clase;
  final String slug;
  final String servicio;
  final String actividad;
  final String tipo;
  final String fecha;
  final String padre;
  final String telefono;
  final String email;
  final String iban;
  final String firma;
  final String origen;

  SolicitudSecretariaModel({
    required this.id,
    required this.alumno,
    required this.clase,
    required this.slug,
    required this.servicio,
    required this.actividad,
    required this.tipo,
    required this.fecha,
    required this.padre,
    required this.telefono,
    required this.email,
    required this.iban,
    required this.firma,
    required this.origen,
  });

  factory SolicitudSecretariaModel.fromJson(Map<String, dynamic> json) {
    return SolicitudSecretariaModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      alumno: json['alumno']?.toString() ?? '',
      clase: json['clase']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      servicio: json['servicio']?.toString() ?? '',
      actividad: json['actividad']?.toString() ?? '',
      tipo: json['tipo']?.toString() ?? '',
      fecha: json['fecha']?.toString() ?? '',
      padre: json['padre']?.toString() ?? '',
      telefono: json['telefono']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      iban: json['iban']?.toString() ?? '',
      firma: json['firma']?.toString() ?? '',
      origen: json['origen']?.toString() ?? '',
    );
  }
}
