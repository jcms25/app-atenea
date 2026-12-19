import 'package:colegia_atenea/models/pedido_comedor_model.dart';
import 'package:colegia_atenea/services/api_class.dart';
import 'package:colegia_atenea/services/app_shared_preferences.dart';
import 'package:colegia_atenea/utils/app_colors.dart';
import 'package:colegia_atenea/utils/app_constants.dart';
import 'package:colegia_atenea/utils/app_textstyle.dart';
import 'package:colegia_atenea/views/custom_widgets/custom_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Pestaña «Pedido de hoy» de Comedor: pedido de menús al cátering de un día, solo lectura (perfil Secretaría).
/// Abre en hoy; se puede cambiar de día. El mensaje se copia para pegarlo en WhatsApp.
class PedidoComedorSecretariaScreen extends StatefulWidget {
  const PedidoComedorSecretariaScreen({super.key, this.recargar});

  /// Avisa de que hay que volver a pedir los datos (por ejemplo, tras guardar en «Gestionar servicio»).
  final Listenable? recargar;

  @override
  State<PedidoComedorSecretariaScreen> createState() =>
      _PedidoComedorSecretariaScreenState();
}

class _PedidoComedorSecretariaScreenState
    extends State<PedidoComedorSecretariaScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  static const List<String> _dias = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo'
  ];
  static const List<String> _meses = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre'
  ];

  late DateTime _fecha;
  PedidoComedorModel? _pedido;
  bool _cargando = true;
  String _error = '';
  int _peticion = 0;

  @override
  void initState() {
    super.initState();
    _fecha = _hoy();
    widget.recargar?.addListener(_cargar);
    _cargar();
  }

  @override
  void dispose() {
    widget.recargar?.removeListener(_cargar);
    super.dispose();
  }

  static DateTime _hoy() {
    final ahora = DateTime.now();
    return DateTime(ahora.year, ahora.month, ahora.day);
  }

  bool get _esHoy => _fecha == _hoy();

  String get _fechaIso =>
      '${_fecha.year.toString().padLeft(4, '0')}-${_fecha.month.toString().padLeft(2, '0')}-${_fecha.day.toString().padLeft(2, '0')}';

  String get _fechaLarga =>
      '${_dias[_fecha.weekday - 1]} ${_fecha.day} de ${_meses[_fecha.month - 1]} de ${_fecha.year}';

  Future<void> _cargar() async {
    final id = ++_peticion;
    setState(() {
      _cargando = true;
      _error = '';
    });
    try {
      final response = await ApiClass().getSecretariaPedido(
        token: AppSharedPreferences.getBasicAthToken() ?? '',
        cookie: AppSharedPreferences.getUserData()?.cookies ?? '',
        fecha: _fechaIso,
      );
      if (!mounted || id != _peticion) return;
      if (response['status'] == true) {
        setState(() {
          _pedido = PedidoComedorModel.fromJson(
              Map<String, dynamic>.from(response['data'] as Map));
          _cargando = false;
        });
      } else {
        setState(() {
          _pedido = null;
          _cargando = false;
          _error = response['Message']?.toString() ??
              'No se pudo cargar el pedido.';
        });
      }
    } catch (e) {
      if (!mounted || id != _peticion) return;
      setState(() {
        _pedido = null;
        _cargando = false;
        _error = '$e';
      });
    }
  }

  void _moverDia(int dias) {
    setState(() {
      _fecha = DateTime(_fecha.year, _fecha.month, _fecha.day + dias);
    });
    _cargar();
  }

  Future<void> _elegirFecha() async {
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      locale: const Locale('es', 'ES'),
    );
    if (elegida == null || !mounted) return;
    setState(() {
      _fecha = DateTime(elegida.year, elegida.month, elegida.day);
    });
    _cargar();
  }

  Future<void> _copiar(String texto) async {
    await Clipboard.setData(ClipboardData(text: texto));
    AppConstants.showCustomToast(status: true, message: 'Mensaje copiado');
  }

  String _menus(int n) => n == 1 ? '1 menú' : '$n menús';

  Widget _caja({required Widget child, Color? borde}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: borde ?? AppColors.primary.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _linea(String texto) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('•  ',
              style: AppTextStyle.getOutfit400(
                  textSize: 15, textColor: AppColors.secondary)),
          Expanded(
            child: Text(texto,
                style: AppTextStyle.getOutfit400(
                    textSize: 15, textColor: AppColors.secondary)),
          ),
        ],
      ),
    );
  }

  Widget _fechaBarra() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => _moverDia(-1),
            icon: const Icon(Icons.chevron_left, color: AppColors.primary),
          ),
          Expanded(
            child: GestureDetector(
              onTap: _elegirFecha,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_fechaLarga,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.getOutfit600(
                          textSize: 15, textColor: AppColors.secondary)),
                  if (!_esHoy)
                    GestureDetector(
                      onTap: () {
                        setState(() => _fecha = _hoy());
                        _cargar();
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text('Ir a hoy',
                            style: AppTextStyle.getOutfit500(
                                textSize: 13, textColor: AppColors.primary)),
                      ),
                    ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () => _moverDia(1),
            icon: const Icon(Icons.chevron_right, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _contenido() {
    if (_cargando) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: LoadingLayout())),
        ],
      );
    }
    final p = _pedido;
    if (p == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Text(_error,
                textAlign: TextAlign.center,
                style: AppTextStyle.getOutfit400(
                    textSize: 15,
                    textColor: AppColors.secondary.withValues(alpha: 0.7))),
          ),
        ],
      );
    }
    if (p.sinServicio) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
        children: [
          _caja(
            borde: Colors.orange.withValues(alpha: 0.4),
            child: Text(
                '${p.mensaje}\nNo hay pedido que enviar al cátering.',
                style: AppTextStyle.getOutfit400(
                    textSize: 15, textColor: AppColors.secondary)),
          ),
        ],
      );
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
      children: [
        if (!p.hayMenu)
          _caja(
            borde: Colors.orange.withValues(alpha: 0.4),
            child: Text(
                'No hay menú registrado para este día: todos los alumnos con intolerancia cuentan como menú especial.',
                style: AppTextStyle.getOutfit400(
                    textSize: 14, textColor: AppColors.secondary)),
          ),
        _caja(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${_menus(p.total)} en total, de los cuales:',
                  style: AppTextStyle.getOutfit600(
                      textSize: 17, textColor: AppColors.secondary)),
              _linea(
                  '${p.normales} ${p.normales == 1 ? 'menú normal' : 'menús normales'}'),
              _linea(
                  '${p.especiales} ${p.especiales == 1 ? 'menú' : 'menús'} para intolerancia${p.especiales > 0 ? ' (${p.detalle})' : ''}'),
              if (p.guarderia > 0) ...[
                const SizedBox(height: 10),
                Text(
                    'Además, ${p.guarderia} de guardería${_detalleGuarderia(p)}.',
                    style: AppTextStyle.getOutfit400(
                        textSize: 15, textColor: AppColors.secondary)),
              ],
              if (p.blandas > 0) ...[
                const SizedBox(height: 10),
                Text(
                    'Y ${p.blandas} ${p.blandas == 1 ? 'dieta blanda' : 'dietas blandas'}.',
                    style: AppTextStyle.getOutfit400(
                        textSize: 15, textColor: AppColors.secondary)),
              ],
            ],
          ),
        ),
        _caja(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mensaje para el cátering',
                  style: AppTextStyle.getOutfit600(
                      textSize: 15, textColor: AppColors.primary)),
              const SizedBox(height: 8),
              SelectableText(p.texto,
                  style: AppTextStyle.getOutfit400(
                      textSize: 14, textColor: AppColors.secondary)),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    elevation: 0.0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => _copiar(p.texto),
                  icon: const Icon(Icons.copy, color: AppColors.white),
                  label: Text('Copiar mensaje',
                      style: AppTextStyle.getOutfit600(
                          textSize: 15, textColor: AppColors.white)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _detalleGuarderia(PedidoComedorModel p) {
    final partes = <String>[];
    if (p.guarderiaTipos.isNotEmpty) partes.add(p.guarderiaTipos);
    if (p.guarderiaIntolerantes > 0) {
      partes.add('${p.guarderiaIntolerantes} con intolerancia');
    }
    return partes.isEmpty ? '' : ' (${partes.join('; ')})';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        _fechaBarra(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _cargar,
            color: AppColors.primary,
            child: _contenido(),
          ),
        ),
      ],
    );
  }
}
