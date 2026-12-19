/// Pedido de menús al cátering de un día (perfil Secretaría).
/// Lo calcula el servidor; en un día sin servicio solo trae el mensaje.
class PedidoComedorModel {
  final String fecha;
  final bool sinServicio;
  final String mensaje;
  final int total;
  final int normales;
  final int especiales;
  final String detalle;
  final int guarderia;
  final String guarderiaTipos;
  final int guarderiaIntolerantes;
  final int blandas;
  final bool hayMenu;
  final String texto;

  PedidoComedorModel({
    required this.fecha,
    required this.sinServicio,
    required this.mensaje,
    required this.total,
    required this.normales,
    required this.especiales,
    required this.detalle,
    required this.guarderia,
    required this.guarderiaTipos,
    required this.guarderiaIntolerantes,
    required this.blandas,
    required this.hayMenu,
    required this.texto,
  });

  static int _entero(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;

  factory PedidoComedorModel.fromJson(Map<String, dynamic> json) {
    return PedidoComedorModel(
      fecha: (json['fecha'] ?? '').toString(),
      sinServicio: json['sin_servicio'] == true,
      mensaje: (json['mensaje'] ?? '').toString(),
      total: _entero(json['total']),
      normales: _entero(json['normales']),
      especiales: _entero(json['especiales']),
      detalle: (json['detalle'] ?? '').toString(),
      guarderia: _entero(json['guarderia']),
      guarderiaTipos: (json['guarderia_tipos'] ?? '').toString(),
      guarderiaIntolerantes: _entero(json['guarderia_intolerantes']),
      blandas: _entero(json['blandas']),
      hayMenu: json['hay_menu'] == true,
      texto: (json['texto'] ?? '').toString(),
    );
  }
}
