import 'package:colegia_atenea/services/api_class.dart';
import 'package:colegia_atenea/services/app_shared_preferences.dart';
import 'package:colegia_atenea/utils/app_colors.dart';
import 'package:colegia_atenea/utils/app_constants.dart';
import 'package:colegia_atenea/utils/app_textstyle.dart';
import 'package:colegia_atenea/views/custom_widgets/custom_app_bar_widget.dart';
import 'package:colegia_atenea/views/custom_widgets/custom_loader.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Color del rol asistente (acordado: naranja).
const Color _colorAsistente = Color(0xFFFFA500);

int? _aInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  return int.tryParse('$v');
}

/// Clave de orden en español: sin acentos ni signos ni espacios, y la ñ después de la n.
String _claveOrden(String texto) {
  const origen = 'áàäâéèëêíìïîóòöôúùüû';
  const destino = 'aaaaeeeeiiiioooouuuu';
  final sb = StringBuffer();
  for (final c in texto.toLowerCase().split('')) {
    final i = origen.indexOf(c);
    final l = i >= 0 ? destino[i] : c;
    if (l == 'ñ') {
      sb.write('n~');
    } else if (RegExp(r'[a-z0-9]').hasMatch(l)) {
      sb.write(l);
    }
  }
  return sb.toString();
}

class _Tipo {
  final int id;
  final String nombre;
  const _Tipo(this.id, this.nombre);
}

class _Nino {
  final int usrId;
  final String nombre;
  final String clase;
  final int claseId;
  final bool asiste;
  final bool fijo;
  final String rol;
  final int? tipoVigente;
  final int? tipoDia;
  final int? tipo;

  const _Nino({
    required this.usrId,
    required this.nombre,
    required this.clase,
    required this.claseId,
    required this.asiste,
    required this.fijo,
    required this.rol,
    required this.tipoVigente,
    required this.tipoDia,
    required this.tipo,
  });

  factory _Nino.fromJson(Map<String, dynamic> j) {
    return _Nino(
      usrId: _aInt(j['wp_usr_id']) ?? 0,
      nombre: '${j['student_name'] ?? ''}',
      clase: '${j['class_name'] ?? ''}',
      claseId: _aInt(j['cid']) ?? 0,
      asiste: '${j['atten']}' == '1',
      fijo: _aInt(j['dining_profile']) == 1,
      rol: '${j['role'] ?? ''}',
      tipoVigente: _aInt(j['id_tipo_vigente']),
      tipoDia: _aInt(j['id_tipo_dia']),
      tipo: _aInt(j['id_tipo']),
    );
  }
}

/// Comedor de guardería para las asistentas: asistencia del día y tipo de menú
/// de los niños de las tres clases de guardería.
class ComedorGuarderiaScreen extends StatefulWidget {
  const ComedorGuarderiaScreen({super.key});

  @override
  State<ComedorGuarderiaScreen> createState() => _ComedorGuarderiaScreenState();
}

class _ComedorGuarderiaScreenState extends State<ComedorGuarderiaScreen> {
  final ApiClass _api = ApiClass();

  DateTime _fecha = DateTime.now();
  List<_Nino> _ninos = [];
  List<_Tipo> _tipos = [];
  bool _cargando = true;
  bool _abierto = false;
  String _aviso = '';
  String _error = '';
  final Set<int> _guardando = {};
  int _peticion = 0;

  String _token() => AppSharedPreferences.getBasicAthToken() ?? '';
  String _cookie() =>
      AppSharedPreferences.getAssistantLoggedInData()?.cookie ?? '';

  String _fechaDmy(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  bool get _esHoy {
    final n = DateTime.now();
    return _fecha.year == n.year && _fecha.month == n.month && _fecha.day == n.day;
  }

  static const List<String> _dias = [
    'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'
  ];

  String _fechaLarga(DateTime d) => '${_dias[d.weekday - 1]} ${_fechaDmy(d)}';

  String _sinHtml(String s) =>
      s.replaceAll(RegExp(r'<[^>]*>'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar({bool mostrarCarga = true}) async {
    final int id = ++_peticion;
    if (mostrarCarga) setState(() => _cargando = true);
    final r = await _api.getComedorGuarderia(
        token: _token(), cookie: _cookie(), fecha: _fechaDmy(_fecha));
    if (!mounted || id != _peticion) return;

    final lista = <_Nino>[];
    final tipos = <_Tipo>[];
    String aviso = '';
    String error = '';
    bool abierto = false;

    if (r is Map && r['status'] == true) {
      for (final e in (r['data'] as List? ?? [])) {
        lista.add(_Nino.fromJson(Map<String, dynamic>.from(e as Map)));
      }
      for (final t in (r['tipos'] as List? ?? [])) {
        final m = Map<String, dynamic>.from(t as Map);
        tipos.add(_Tipo(_aInt(m['id']) ?? 0, '${m['nombre'] ?? ''}'));
      }
      final ds = r['DiningSettings'];
      if (ds is Map) {
        abierto = '${ds['checkClosgingtime']}' == 'open';
        if (!abierto) aviso = _sinHtml('${ds['todaymsg'] ?? ''}');
      }
    } else if (r is Map && r['sin_servicio'] == true) {
      aviso = '${r['Message'] ?? 'No hay servicio de comedor este día'}';
    } else if (r is Map) {
      error = '${r['Message'] ?? 'No se pudo cargar'}';
    } else {
      error = 'No se pudo cargar';
    }

    // Primero por curso (0-1, 1-2, 2-3) y dentro de cada curso por apellidos, a la española
    lista.sort((a, b) {
      final c = _claveOrden(a.clase).compareTo(_claveOrden(b.clase));
      if (c != 0) return c;
      if (a.claseId != b.claseId) return a.claseId.compareTo(b.claseId);
      return _claveOrden(a.nombre).compareTo(_claveOrden(b.nombre));
    });

    setState(() {
      _ninos = lista;
      _tipos = tipos;
      _abierto = abierto;
      _aviso = aviso;
      _error = error;
      _cargando = false;
    });
  }

  void _cambiarDia(int delta) {
    setState(() => _fecha = _fecha.add(Duration(days: delta)));
    _cargar();
  }

  Future<void> _elegirFecha() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
      locale: const Locale('es', 'ES'),
    );
    if (d != null) {
      setState(() => _fecha = d);
      _cargar();
    }
  }

  String _nombreTipo(int? id) {
    if (id == null) return 'Sin tipo';
    for (final t in _tipos) {
      if (t.id == id) return t.nombre;
    }
    return 'Tipo $id';
  }

  Future<void> _marcarAsistencia(_Nino n, bool asiste) async {
    setState(() => _guardando.add(n.usrId));
    final r = await _api.postComedorGuarderiaAsistencia(
      token: _token(),
      cookie: _cookie(),
      fecha: _fechaDmy(_fecha),
      studentId: n.usrId,
      asiste: asiste,
    );
    if (!mounted) return;
    final ok = r is Map && r['status'] == true;
    final blocked = (r is Map ? r['blocked'] : null) as List? ?? [];
    if (blocked.isNotEmpty) {
      final b = blocked.first as Map;
      AppConstants.showCustomToast(
          status: false,
          message:
              'El aviso de ${b['student_name']} lo hizo ${b['sent_by']} y no puedes cambiarlo');
    } else {
      AppConstants.showCustomToast(
          status: ok, message: '${r is Map ? (r['Message'] ?? '') : ''}');
    }
    await _cargar(mostrarCarga: false);
    if (mounted) setState(() => _guardando.remove(n.usrId));
  }

  Future<void> _guardarTipo(_Nino n, int idTipo, bool soloHoy) async {
    setState(() => _guardando.add(n.usrId));
    final r = soloHoy
        ? await _api.postGuarderiaTipoDia(
            token: _token(),
            cookie: _cookie(),
            fecha: _fechaDmy(_fecha),
            studentId: n.usrId,
            idTipo: idTipo)
        : await _api.postGuarderiaTipo(
            token: _token(),
            cookie: _cookie(),
            fecha: _fechaDmy(_fecha),
            studentId: n.usrId,
            idTipo: idTipo);
    if (!mounted) return;
    AppConstants.showCustomToast(
        status: r is Map && r['status'] == true,
        message: '${r is Map ? (r['Message'] ?? '') : ''}');
    await _cargar(mostrarCarga: false);
    if (mounted) setState(() => _guardando.remove(n.usrId));
  }

  void _abrirSelectorTipo(_Nino n) {
    bool soloHoy = n.tipoDia != null;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setM) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(n.nombre,
                    style: AppTextStyle.getOutfit600(
                        textSize: 16, textColor: AppColors.secondary)),
                const SizedBox(height: 4),
                Text('Habitual: ${_nombreTipo(n.tipoVigente)}',
                    style: AppTextStyle.getOutfit400(
                        textSize: 13, textColor: AppColors.greyColor)),
                const SizedBox(height: 12),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Desde hoy')),
                    ButtonSegment(value: true, label: Text('Solo hoy')),
                  ],
                  selected: {soloHoy},
                  onSelectionChanged: (s) => setM(() => soloHoy = s.first),
                ),
                const SizedBox(height: 4),
                Text(
                    soloHoy
                        ? 'Solo cambia el menú de este día.'
                        : 'Cambia el tipo del niño a partir de este día.',
                    style: AppTextStyle.getOutfit400(
                        textSize: 12, textColor: AppColors.greyColor)),
                const SizedBox(height: 8),
                ..._tipos.map((t) {
                  final actual = soloHoy
                      ? (n.tipoDia ?? n.tipoVigente) == t.id
                      : n.tipoVigente == t.id;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                        actual
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: AppColors.primary),
                    title: Text(t.nombre,
                        style: AppTextStyle.getOutfit500(
                            textSize: 15, textColor: AppColors.secondary)),
                    onTap: () {
                      Navigator.pop(ctx);
                      _guardarTipo(n, t.id, soloHoy);
                    },
                  );
                }),
                if (n.tipoDia != null)
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _guardarTipo(n, 0, true);
                    },
                    icon: const Icon(Icons.undo, size: 18),
                    label: const Text('Quitar el cambio de hoy'),
                  ),
              ],
            ),
          );
        });
      },
    );
  }

  Color _colorRol(String rol) {
    switch (rol) {
      case 'assistant':
      case 'teacher':
        return _colorAsistente;
      case 'parent':
        return AppColors.red;
      case 'administrator':
      case 'secretaria':
        return AppColors.blue;
      default:
        return AppColors.greyColor;
    }
  }

  String _textoRol(String rol) {
    switch (rol) {
      case 'assistant':
      case 'teacher':
        return 'Avisado por asistencia';
      case 'parent':
        return 'Avisado por la familia';
      case 'administrator':
      case 'secretaria':
        return 'Avisado por Secretaría';
      default:
        return '';
    }
  }

  Widget _barraFecha() {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          IconButton(
              onPressed: () => _cambiarDia(-1),
              icon: const Icon(Icons.chevron_left, color: AppColors.primary)),
          Expanded(
            child: InkWell(
              onTap: _elegirFecha,
              child: Column(
                children: [
                  Text(_fechaLarga(_fecha),
                      textAlign: TextAlign.center,
                      style: AppTextStyle.getOutfit600(
                          textSize: 15, textColor: AppColors.secondary)),
                  if (!_esHoy)
                    GestureDetector(
                      onTap: () {
                        setState(() => _fecha = DateTime.now());
                        _cargar();
                      },
                      child: Text('Ir a hoy',
                          style: AppTextStyle.getOutfit500(
                              textSize: 12, textColor: AppColors.primary)),
                    ),
                ],
              ),
            ),
          ),
          IconButton(
              onPressed: () => _cambiarDia(1),
              icon: const Icon(Icons.chevron_right, color: AppColors.primary)),
        ],
      ),
    );
  }

  Widget _resumen() {
    final asisten = _ninos.where((n) => n.asiste).toList();
    final partes = <String>['Asisten ${asisten.length} de ${_ninos.length}'];
    for (final t in _tipos) {
      final c = asisten.where((n) => n.tipo == t.id).length;
      if (c > 0) partes.add('${t.nombre}: $c');
    }
    final sin = asisten.where((n) => n.tipo == null).length;
    if (sin > 0) partes.add('Sin tipo: $sin');
    return Container(
      width: double.infinity,
      color: AppColors.color10,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Text(partes.join('  ·  '),
          style: AppTextStyle.getOutfit500(
              textSize: 13, textColor: AppColors.secondary)),
    );
  }

  Widget _tarjeta(_Nino n) {
    final editable = _abierto && !_guardando.contains(n.usrId);
    final rolTexto = _textoRol(n.rol);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n.nombre,
                          style: AppTextStyle.getOutfit600(
                              textSize: 15, textColor: AppColors.secondary)),
                      const SizedBox(height: 2),
                      Text(
                          n.fijo ? 'Fijo' : 'Ocasional',
                          style: AppTextStyle.getOutfit400(
                              textSize: 12, textColor: AppColors.greyColor)),
                    ],
                  ),
                ),
                if (_guardando.contains(n.usrId))
                  const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2))
                else
                  Switch(
                    value: n.asiste,
                    activeThumbColor: AppColors.green,
                    onChanged:
                        editable ? (v) => _marcarAsistencia(n, v) : null,
                  ),
              ],
            ),
            if (rolTexto.isNotEmpty)
              Row(
                children: [
                  Icon(Icons.circle, size: 10, color: _colorRol(n.rol)),
                  const SizedBox(width: 6),
                  Text(rolTexto,
                      style: AppTextStyle.getOutfit400(
                          textSize: 12, textColor: _colorRol(n.rol))),
                ],
              ),
            if (n.asiste) ...[
              const SizedBox(height: 6),
              InkWell(
                onTap: editable ? () => _abrirSelectorTipo(n) : null,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: n.tipo == null
                        ? AppColors.red.withValues(alpha: 0.08)
                        : AppColors.color10,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.restaurant,
                          size: 16, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          n.tipoDia != null
                              ? 'Hoy: ${_nombreTipo(n.tipoDia)} (habitual: ${_nombreTipo(n.tipoVigente)})'
                              : 'Menú: ${_nombreTipo(n.tipo)}',
                          style: AppTextStyle.getOutfit500(
                              textSize: 13,
                              textColor: n.tipo == null
                                  ? AppColors.red
                                  : AppColors.secondary),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_drop_down,
                          size: 18, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _cabeceraCurso(String clase, int asisten, int total) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      color: AppColors.primary.withValues(alpha: 0.08),
      child: Text('$clase  ·  asisten $asisten de $total',
          style: AppTextStyle.getOutfit600(
              textSize: 13, textColor: AppColors.primary)),
    );
  }

  List<Widget> _filas() {
    final filas = <Widget>[];
    int i = 0;
    while (i < _ninos.length) {
      final claseId = _ninos[i].claseId;
      int j = i;
      while (j < _ninos.length && _ninos[j].claseId == claseId) {
        j++;
      }
      final grupo = _ninos.sublist(i, j);
      filas.add(_cabeceraCurso(
          grupo.first.clase, grupo.where((n) => n.asiste).length, grupo.length));
      filas.addAll(grupo.map(_tarjeta));
      i = j;
    }
    return filas;
  }

  Widget _cuerpo() {
    if (_cargando) {
      return ListView(children: const [
        Padding(padding: EdgeInsets.all(24), child: Center(child: LoadingLayout()))
      ]);
    }
    if (_error.isNotEmpty || (_ninos.isEmpty && _aviso.isNotEmpty)) {
      return ListView(children: [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error.isNotEmpty ? _error : _aviso,
              textAlign: TextAlign.center,
              style: AppTextStyle.getOutfit500(
                  textSize: 15, textColor: AppColors.secondary)),
        ),
      ]);
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        if (_aviso.isNotEmpty)
          Container(
            width: double.infinity,
            color: AppColors.orange.withValues(alpha: 0.4),
            padding: const EdgeInsets.all(10),
            child: Text(_aviso,
                style: AppTextStyle.getOutfit500(
                    textSize: 13, textColor: AppColors.secondary)),
          ),
        _resumen(),
        const SizedBox(height: 4),
        ..._filas(),
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBarWidget(
        title: Text('Gestionar servicio',
            style: AppTextStyle.getOutfit600(
                textSize: 20, textColor: AppColors.white)),
        onLeadingIconClicked: () => Get.back(),
      ),
      body: Column(
        children: [
          _barraFecha(),
          const Divider(height: 1),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _cargar(mostrarCarga: false),
              child: _cuerpo(),
            ),
          ),
        ],
      ),
    );
  }
}
