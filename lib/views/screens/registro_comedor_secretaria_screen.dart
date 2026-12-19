import 'dart:async';

import 'package:colegia_atenea/services/api_class.dart';
import 'package:colegia_atenea/services/app_shared_preferences.dart';
import 'package:colegia_atenea/utils/app_colors.dart';
import 'package:colegia_atenea/utils/app_constants.dart';
import 'package:colegia_atenea/utils/app_textstyle.dart';
import 'package:colegia_atenea/views/custom_widgets/custom_loader.dart';
import 'package:flutter/material.dart';

int? _aInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  return int.tryParse('$v');
}

bool _aBool(dynamic v) => v == true || '$v' == '1';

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

/// Clave de búsqueda: como el orden, pero la ñ cuenta como n, para encontrar «Peña» escribiendo «pena».
String _claveBusqueda(String texto) => _claveOrden(texto).replaceAll('n~', 'n');

enum _Filtro { todos, noAsisten, cambios }

Color? _colorHex(String texto) {
  final h = texto.replaceAll('#', '').trim();
  if (h.length != 6) return null;
  final v = int.tryParse(h, radix: 16);
  return v == null ? null : Color(0xFF000000 | v);
}

class _Tipo {
  final int id;
  final String nombre;
  const _Tipo(this.id, this.nombre);
}

/// Un alumno del registro diario, con lo que hay guardado y lo que se ha cambiado sin guardar.
class _Fila {
  final int id;
  final int cid;
  final String clase;
  final String nombre;
  final bool fijo;
  final bool guarderia;
  final bool asisteOriginal;
  final bool facturado;
  final bool nuevo;
  final String enviadoPor;
  final Color color;
  final int? idTipo;
  final int? idTipoVigente;
  final int? idTipoDia;

  bool asiste;
  int? tipoNuevo;
  bool tipoSoloHoy;

  _Fila({
    required this.id,
    required this.cid,
    required this.clase,
    required this.nombre,
    required this.fijo,
    required this.guarderia,
    required this.asisteOriginal,
    required this.facturado,
    required this.nuevo,
    required this.enviadoPor,
    required this.color,
    required this.idTipo,
    this.idTipoVigente,
    this.idTipoDia,
  })  : asiste = asisteOriginal,
        tipoNuevo = null,
        tipoSoloHoy = !fijo;

  factory _Fila.desdeServidor(Map<String, dynamic> j, {required bool guarderia}) {
    final rol = '${j['rol'] ?? ''}';
    return _Fila(
      id: _aInt(j['id']) ?? 0,
      cid: _aInt(j['cid']) ?? 0,
      clase: '${j['clase'] ?? ''}',
      nombre: '${j['nombre'] ?? ''}',
      fijo: _aBool(j['fijo']),
      guarderia: guarderia,
      asisteOriginal: _aBool(j['asiste']),
      facturado: _aBool(j['facturado']),
      nuevo: false,
      enviadoPor: '${j['enviado_por'] ?? ''}',
      color: _colorHex('${j['color'] ?? ''}') ?? _colorDeRol(rol),
      idTipo: _aInt(j['id_tipo']),
      idTipoVigente: _aInt(j['id_tipo_vigente']),
      idTipoDia: _aInt(j['id_tipo_dia']),
    );
  }

  /// Ocasional que Secretaría acaba de añadir desde la búsqueda: aún no está guardado.
  factory _Fila.ocasionalNuevo(Map<String, dynamic> j) {
    return _Fila(
      id: _aInt(j['id']) ?? 0,
      cid: _aInt(j['cid']) ?? 0,
      clase: '${j['clase'] ?? ''}',
      nombre: '${j['nombre'] ?? ''}',
      fijo: false,
      guarderia: _aBool(j['gua']),
      asisteOriginal: false,
      facturado: false,
      nuevo: true,
      enviadoPor: '',
      color: AppColors.blue,
      idTipo: null,
    )..asiste = true;
  }

  static Color _colorDeRol(String rol) {
    switch (rol) {
      case 'parent':
        return AppColors.red;
      case 'teacher':
        return const Color(0xFF008000);
      case 'assistant':
        return const Color(0xFFFFA500);
      case 'administrator':
      case 'secretaria':
        return AppColors.blue;
      default:
        return AppColors.greyColor;
    }
  }

  bool get cambiaAsistencia => asiste != asisteOriginal;
  bool get cambiaTipo => guarderia && asiste && tipoNuevo != null;
  bool get hayCambio => cambiaAsistencia || cambiaTipo;
  // tipoNuevo == 0 significa «quitar el cambio de hoy»: vale el menú habitual
  int? get tipoEfectivo => tipoNuevo == 0 ? idTipoVigente : (tipoNuevo ?? idTipo);
}

/// Pestaña «Gestionar servicio» de Comedor (perfil Secretaría): el Registro diario de la web.
/// Fijos, días sueltos y guardería de un día, con un único botón Guardar que envía solo lo cambiado.
class RegistroComedorSecretariaScreen extends StatefulWidget {
  const RegistroComedorSecretariaScreen({super.key, this.onGuardado});

  /// Se llama cuando se han guardado cambios, para que otras pestañas se actualicen.
  final VoidCallback? onGuardado;

  @override
  State<RegistroComedorSecretariaScreen> createState() =>
      _RegistroComedorSecretariaScreenState();
}

class _RegistroComedorSecretariaScreenState
    extends State<RegistroComedorSecretariaScreen>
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

  final ApiClass _api = ApiClass();

  late DateTime _fecha;
  List<_Fila> _fijos = [];
  List<_Fila> _sueltos = [];
  List<_Fila> _guarderia = [];
  List<_Tipo> _tipos = [];
  bool _cargando = true;
  bool _guardando = false;
  bool _abierto = true;
  bool _sinServicio = false;
  String _mensaje = '';
  String _error = '';
  int _peticion = 0;
  Timer? _debounce;
  final TextEditingController _buscadorCtrl = TextEditingController();
  String _busqueda = '';
  _Filtro _filtro = _Filtro.todos;
  // Solo una clase de fijos abierta a la vez; al cargar por primera vez se abre la primera
  int? _claseAbierta;
  bool _primeraCarga = true;

  @override
  void initState() {
    super.initState();
    _fecha = _hoy();
    _cargar();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _buscadorCtrl.dispose();
    super.dispose();
  }

  static DateTime _hoy() {
    final ahora = DateTime.now();
    return DateTime(ahora.year, ahora.month, ahora.day);
  }

  bool get _esHoy => _fecha == _hoy();

  String get _fechaDmy =>
      '${_fecha.day.toString().padLeft(2, '0')}/${_fecha.month.toString().padLeft(2, '0')}/${_fecha.year}';

  String get _fechaLarga =>
      '${_dias[_fecha.weekday - 1]} ${_fecha.day} de ${_meses[_fecha.month - 1]} de ${_fecha.year}';

  String _token() => AppSharedPreferences.getBasicAthToken() ?? '';
  String _cookie() => AppSharedPreferences.getUserData()?.cookies ?? '';

  List<_Fila> _todas() => [..._fijos, ..._sueltos, ..._guarderia];

  int get _pendientes => _todas().where((f) => f.hayCambio).length;

  int get _asistenComedor =>
      [..._fijos, ..._sueltos].where((f) => f.asiste).length;

  int get _asistenGuarderia => _guarderia.where((f) => f.asiste).length;

  // Orden de la web: por clase y, dentro de ella, por apellidos a la española (sin acentos).
  int _comparar(_Fila a, _Fila b) {
    if (a.cid != b.cid) return a.cid.compareTo(b.cid);
    return _claveOrden(a.nombre).compareTo(_claveOrden(b.nombre));
  }

  List<_Fila> _filasDe(dynamic datos, {required bool guarderia}) {
    final lista = <_Fila>[];
    for (final e in (datos as List? ?? [])) {
      lista.add(_Fila.desdeServidor(Map<String, dynamic>.from(e as Map),
          guarderia: guarderia));
    }
    lista.sort(_comparar);
    return lista;
  }

  Future<void> _cargar({bool mostrarCarga = true}) async {
    final id = ++_peticion;
    if (mostrarCarga) {
      setState(() {
        _cargando = true;
        _error = '';
      });
    }
    try {
      final r = await _api.getSecretariaRegistro(
          token: _token(), cookie: _cookie(), fecha: _fechaDmy);
      if (!mounted || id != _peticion) return;
      if (r is Map && r['status'] == true) {
        final tipos = <_Tipo>[];
        for (final t in (r['tipos'] as List? ?? [])) {
          final m = Map<String, dynamic>.from(t as Map);
          tipos.add(_Tipo(_aInt(m['id']) ?? 0, '${m['nombre'] ?? ''}'));
        }
        setState(() {
          _fijos = _filasDe(r['fijos'], guarderia: false);
          _sueltos = _filasDe(r['sueltos'], guarderia: false);
          _guarderia = _filasDe(r['guarderia'], guarderia: true);
          _tipos = tipos;
          _abierto = r['cerrado'] != true;
          _mensaje = '${r['mensaje'] ?? ''}';
          _sinServicio = false;
          _error = '';
          _cargando = false;
          if (_primeraCarga && _fijos.isNotEmpty) {
            _claseAbierta = _fijos.first.cid;
            _primeraCarga = false;
          }
        });
      } else if (r is Map && r['sin_servicio'] == true) {
        setState(() {
          _fijos = [];
          _sueltos = [];
          _guarderia = [];
          _sinServicio = true;
          _mensaje = '${r['Message'] ?? 'Este día no hay servicio de comedor.'}';
          _error = '';
          _cargando = false;
        });
      } else {
        setState(() {
          _fijos = [];
          _sueltos = [];
          _guarderia = [];
          _sinServicio = false;
          _cargando = false;
          _error =
              '${r is Map ? (r['Message'] ?? 'No se pudo cargar el registro.') : 'No se pudo cargar el registro.'}';
        });
      }
    } catch (e) {
      if (!mounted || id != _peticion) return;
      setState(() {
        _cargando = false;
        _error = '$e';
      });
    }
  }

  Future<bool> _confirmarDescarte() async {
    if (_pendientes == 0) return true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cambios sin guardar'),
        content: Text(
            'Hay $_pendientes ${_pendientes == 1 ? 'cambio' : 'cambios'} sin guardar. ¿Quieres descartarlos?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Seguir editando')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Descartar')),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _irA(DateTime nueva) async {
    if (!await _confirmarDescarte()) return;
    if (!mounted) return;
    setState(() => _fecha = DateTime(nueva.year, nueva.month, nueva.day));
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
    await _irA(elegida);
  }

  Future<void> _recargar() async {
    if (!await _confirmarDescarte()) return;
    await _cargar(mostrarCarga: false);
  }

  String _nombreTipo(int? id) {
    if (id == null) return 'Sin tipo';
    for (final t in _tipos) {
      if (t.id == id) return t.nombre;
    }
    return 'Tipo $id';
  }

  void _cambiarAsistencia(_Fila f, bool valor) {
    setState(() {
      f.asiste = valor;
      if (!valor && f.nuevo) {
        _sueltos.remove(f);
        _guarderia.remove(f);
      }
    });
  }

  // ---- Guardar -------------------------------------------------------------

  Future<void> _guardar() async {
    final todas = _todas();
    final asistencia = todas.where((f) => f.cambiaAsistencia).toList();
    final tipos = todas.where((f) => f.cambiaTipo).toList();

    // Mismo requisito que la web: un niño de guardería que pasa a asistir necesita tipo de menú
    for (final f in asistencia) {
      if (f.guarderia && f.asiste && f.tipoEfectivo == null) {
        AppConstants.showCustomToast(
            status: false, message: 'Elige el tipo de menú de ${f.nombre}.');
        return;
      }
    }

    setState(() => _guardando = true);
    final fecha = _fechaDmy;
    bool todoBien = true;

    if (asistencia.isNotEmpty) {
      final r = await _api.postSecretariaRegistro(
        token: _token(),
        cookie: _cookie(),
        fecha: fecha,
        cambios: [
          for (final f in asistencia) {'id': f.id, 'asiste': f.asiste}
        ],
      );
      if (!mounted) return;
      if (r is Map && r['status'] == true) {
        final blocked = (r['blocked'] as List?) ?? [];
        if (blocked.isNotEmpty) {
          todoBien = false;
          AppConstants.showCustomToast(
              status: false,
              message:
                  '${blocked.length == 1 ? 'Un alumno no se ha podido cambiar' : '${blocked.length} alumnos no se han podido cambiar'} porque el día ya está facturado.');
        }
      } else {
        setState(() => _guardando = false);
        AppConstants.showCustomToast(
            status: false,
            message:
                '${r is Map ? (r['Message'] ?? 'No se pudo guardar.') : 'No se pudo guardar.'}');
        return;
      }
    }

    for (final f in tipos) {
      // Un cambio «desde hoy» no borra la excepción de este día: se quita antes para que no la tape
      if (!f.tipoSoloHoy && f.idTipoDia != null) {
        await _api.postGuarderiaTipoDia(
            token: _token(),
            cookie: _cookie(),
            fecha: fecha,
            studentId: f.id,
            idTipo: 0);
        if (!mounted) return;
      }
      final r = f.tipoSoloHoy
          ? await _api.postGuarderiaTipoDia(
              token: _token(),
              cookie: _cookie(),
              fecha: fecha,
              studentId: f.id,
              idTipo: f.tipoNuevo!)
          : await _api.postGuarderiaTipo(
              token: _token(),
              cookie: _cookie(),
              fecha: fecha,
              studentId: f.id,
              idTipo: f.tipoNuevo!);
      if (!mounted) return;
      if (!(r is Map && r['status'] == true)) {
        todoBien = false;
        AppConstants.showCustomToast(
            status: false,
            message:
                'Menú de ${f.nombre}: ${r is Map ? (r['Message'] ?? 'no se pudo guardar') : 'no se pudo guardar'}');
      }
    }

    if (todoBien) {
      AppConstants.showCustomToast(status: true, message: 'Cambios guardados');
    }
    await _cargar(mostrarCarga: false);
    if (mounted) setState(() => _guardando = false);
    widget.onGuardado?.call();
  }

  // ---- Selector de tipo de menú (guardería) ---------------------------------

  void _abrirSelectorTipo(_Fila f) {
    bool soloHoy = f.tipoSoloHoy;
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
                Text(f.nombre,
                    style: AppTextStyle.getOutfit600(
                        textSize: 16, textColor: AppColors.secondary)),
                const SizedBox(height: 4),
                Text(
                    f.fijo && f.idTipoVigente != null
                        ? 'Habitual: ${_nombreTipo(f.idTipoVigente)}'
                        : (f.idTipo == null
                            ? 'Sin tipo de menú asignado'
                            : 'Ahora: ${_nombreTipo(f.idTipo)}'),
                    style: AppTextStyle.getOutfit400(
                        textSize: 13, textColor: AppColors.greyColor)),
                if (f.fijo && f.idTipoDia != null)
                  Text('Hoy tiene un cambio: ${_nombreTipo(f.idTipoDia)}',
                      style: AppTextStyle.getOutfit500(
                          textSize: 13, textColor: Colors.deepOrange)),
                const SizedBox(height: 12),
                if (f.fijo) ...[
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
                ] else
                  Text('Ocasional: el menú vale solo para este día.',
                      style: AppTextStyle.getOutfit400(
                          textSize: 12, textColor: AppColors.greyColor)),
                const SizedBox(height: 8),
                ..._tipos.map((t) {
                  final actual = f.fijo
                      ? (soloHoy
                          ? (f.idTipoDia ?? f.idTipoVigente) == t.id
                          : f.idTipoVigente == t.id)
                      : f.tipoEfectivo == t.id;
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
                      setState(() {
                        f.tipoSoloHoy = f.fijo ? soloHoy : true;
                        if (!f.fijo) {
                          // Elegir el tipo que ya tiene no es un cambio
                          f.tipoNuevo =
                              (t.id == f.idTipo && !f.cambiaAsistencia)
                                  ? null
                                  : t.id;
                        } else if (t.id == f.idTipoVigente) {
                          // Volver al menú habitual: si hoy hay un cambio, se quita; si no, no hay nada que hacer
                          f.tipoSoloHoy = true;
                          f.tipoNuevo = f.idTipoDia != null ? 0 : null;
                        } else if (soloHoy) {
                          f.tipoNuevo = t.id == f.idTipoDia ? null : t.id;
                        } else {
                          f.tipoNuevo = t.id;
                        }
                      });
                    },
                  );
                }),
                if (f.fijo && f.idTipoDia != null)
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      setState(() {
                        f.tipoSoloHoy = true;
                        f.tipoNuevo = 0;
                      });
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

  // ---- Añadir ocasional -----------------------------------------------------

  void _abrirBuscador() {
    List<Map<String, dynamic>> resultados = [];
    bool buscando = false;
    String consulta = '';
    bool abierta = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setM) {
          Future<void> buscar(String texto) async {
            final q = texto.trim();
            consulta = q;
            if (q.length < 2) {
              setM(() {
                resultados = [];
                buscando = false;
              });
              return;
            }
            setM(() => buscando = true);
            final r = await _api.getSecretariaRegistroBuscar(
                token: _token(), cookie: _cookie(), texto: q);
            if (!abierta || q != consulta) return;
            final lista = <Map<String, dynamic>>[];
            if (r is Map && r['status'] == true) {
              for (final e in (r['alumnos'] as List? ?? [])) {
                lista.add(Map<String, dynamic>.from(e as Map));
              }
            }
            setM(() {
              resultados = lista;
              buscando = false;
            });
          }

          final yaEnLista = _todas().map((f) => f.id).toSet();
          final visibles =
              resultados.where((a) => !yaEnLista.contains(_aInt(a['id']))).toList();

          return Padding(
            padding: EdgeInsets.fromLTRB(
                16, 16, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Añadir ocasional',
                      style: AppTextStyle.getOutfit600(
                          textSize: 17, textColor: AppColors.secondary)),
                  const SizedBox(height: 4),
                  Text('Busca al alumno por nombre o apellidos.',
                      style: AppTextStyle.getOutfit400(
                          textSize: 12, textColor: AppColors.greyColor)),
                  const SizedBox(height: 10),
                  TextField(
                    autofocus: true,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Nombre o apellidos',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                      isDense: true,
                    ),
                    onChanged: (t) {
                      _debounce?.cancel();
                      _debounce = Timer(
                          const Duration(milliseconds: 400), () => buscar(t));
                    },
                  ),
                  const SizedBox(height: 8),
                  if (buscando) const LinearProgressIndicator(minHeight: 2),
                  Expanded(
                    child: visibles.isEmpty
                        ? Center(
                            child: Text(
                                consulta.length < 2
                                    ? 'Escribe al menos 2 letras'
                                    : (buscando ? '' : 'Sin resultados'),
                                style: AppTextStyle.getOutfit400(
                                    textSize: 14,
                                    textColor: AppColors.greyColor)),
                          )
                        : ListView.separated(
                            itemCount: visibles.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (_, i) {
                              final a = visibles[i];
                              final gua = _aBool(a['gua']);
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text('${a['nombre']}',
                                    style: AppTextStyle.getOutfit500(
                                        textSize: 15,
                                        textColor: AppColors.secondary)),
                                subtitle: Text(
                                    '${a['clase']}${gua ? ' · guardería' : ''}',
                                    style: AppTextStyle.getOutfit400(
                                        textSize: 12,
                                        textColor: AppColors.greyColor)),
                                trailing: const Icon(Icons.add_circle_outline,
                                    color: AppColors.primary),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  _anadirOcasional(a);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        });
      },
    ).whenComplete(() {
      abierta = false;
      _debounce?.cancel();
    });
  }

  void _anadirOcasional(Map<String, dynamic> alumno) {
    final f = _Fila.ocasionalNuevo(alumno);
    setState(() {
      if (f.guarderia) {
        _guarderia = [..._guarderia, f]..sort(_comparar);
      } else {
        _sueltos = [..._sueltos, f]..sort(_comparar);
      }
    });
    // Un niño de guardería necesita su tipo de menú antes de guardar
    if (f.guarderia) _abrirSelectorTipo(f);
  }

  // ---- Interfaz ----------------------------------------------------------------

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
            onPressed: () => _irA(_fecha.subtract(const Duration(days: 1))),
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
                      onTap: () => _irA(_hoy()),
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
            onPressed: () => _irA(_fecha.add(const Duration(days: 1))),
            icon: const Icon(Icons.chevron_right, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _punto(Color c, String texto) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: c),
        const SizedBox(width: 4),
        Text(texto,
            style: AppTextStyle.getOutfit400(
                textSize: 12, textColor: AppColors.secondary)),
      ],
    );
  }

  Widget _resumen() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.color10,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
              'Comedor: $_asistenComedor  ·  Guardería: $_asistenGuarderia',
              style: AppTextStyle.getOutfit600(
                  textSize: 15, textColor: AppColors.secondary)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              _punto(AppColors.red, 'Familia'),
              _punto(const Color(0xFF008000), 'Profesor'),
              _punto(const Color(0xFFFFA500), 'Asistente'),
              _punto(AppColors.blue, 'Secretaría'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _titulo(String texto, {Widget? accion}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(texto,
                style: AppTextStyle.getOutfit600(
                    textSize: 17, textColor: AppColors.primary)),
          ),
          if (accion != null) accion,
        ],
      ),
    );
  }

  Widget _cabeceraClase(String clase, int asisten, int total) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      color: AppColors.primary.withValues(alpha: 0.08),
      child: Text('$clase  ·  asisten $asisten de $total',
          style: AppTextStyle.getOutfit600(
              textSize: 13, textColor: AppColors.primary)),
    );
  }

  List<Widget> _porClase(List<_Fila> filas) {
    final out = <Widget>[];
    int i = 0;
    while (i < filas.length) {
      final cid = filas[i].cid;
      int j = i;
      while (j < filas.length && filas[j].cid == cid) {
        j++;
      }
      final grupo = filas.sublist(i, j);
      out.add(_cabeceraClase(
          grupo.first.clase, grupo.where((f) => f.asiste).length, grupo.length));
      out.addAll(grupo.map(_tarjeta));
      i = j;
    }
    return out;
  }

  Widget _tarjeta(_Fila f) {
    final editable = _abierto && !f.facturado && !_guardando;
    final subtitulo = <String>[
      if (f.guarderia) (f.fijo ? 'Fijo' : 'Ocasional'),
      if (f.nuevo) 'Nuevo, sin guardar',
    ].join(' · ');
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: f.hayCambio
            ? AppColors.primary.withValues(alpha: 0.07)
            : AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: f.hayCambio
                ? AppColors.primary.withValues(alpha: 0.5)
                : AppColors.greyColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.nombre,
                        style: AppTextStyle.getOutfit600(
                            textSize: 14, textColor: AppColors.secondary)),
                    if (subtitulo.isNotEmpty)
                      Text(subtitulo,
                          style: AppTextStyle.getOutfit400(
                              textSize: 12, textColor: AppColors.greyColor)),
                    if (f.enviadoPor.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Row(
                          children: [
                            Icon(Icons.circle, size: 9, color: f.color),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(f.enviadoPor,
                                  style: AppTextStyle.getOutfit400(
                                      textSize: 12, textColor: f.color)),
                            ),
                          ],
                        ),
                      ),
                    if (f.facturado)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text('Facturado: no se puede cambiar',
                            style: AppTextStyle.getOutfit500(
                                textSize: 12, textColor: Colors.orange)),
                      ),
                  ],
                ),
              ),
              Switch(
                value: f.asiste,
                activeThumbColor: AppColors.green,
                onChanged: editable ? (v) => _cambiarAsistencia(f, v) : null,
              ),
            ],
          ),
          if (f.guarderia && f.asiste) ...[
            const SizedBox(height: 4),
            InkWell(
              onTap: editable ? () => _abrirSelectorTipo(f) : null,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: f.tipoEfectivo == null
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
                        f.tipoNuevo == 0
                            ? 'Menú: ${_nombreTipo(f.idTipoVigente)} (se quitará el cambio de hoy, sin guardar)'
                            : (f.tipoNuevo != null
                                ? 'Menú: ${_nombreTipo(f.tipoNuevo)} (${f.tipoSoloHoy ? 'solo hoy' : 'desde hoy'}, sin guardar)'
                                : (f.fijo &&
                                        f.idTipoDia != null &&
                                        f.idTipoVigente != null
                                    ? 'Hoy: ${_nombreTipo(f.idTipoDia)} (habitual: ${_nombreTipo(f.idTipoVigente)})'
                                    : 'Menú: ${_nombreTipo(f.idTipo)}')),
                        style: AppTextStyle.getOutfit500(
                            textSize: 13,
                            textColor: f.tipoEfectivo == null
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
    );
  }

  Widget _mensajeCentrado(String texto) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: Text(texto,
              textAlign: TextAlign.center,
              style: AppTextStyle.getOutfit400(
                  textSize: 15,
                  textColor: AppColors.secondary.withValues(alpha: 0.7))),
        ),
      ],
    );
  }

  Widget _contenido() {
    if (_cargando) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          Padding(
              padding: EdgeInsets.all(24), child: Center(child: LoadingLayout())),
        ],
      );
    }
    if (_error.isNotEmpty) return _mensajeCentrado(_error);
    if (_sinServicio) return _mensajeCentrado(_mensaje);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (!_abierto && _mensaje.isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.orange.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(_mensaje,
                style: AppTextStyle.getOutfit500(
                    textSize: 13, textColor: AppColors.secondary)),
          ),
        _resumen(),
        _titulo('Fijos'),
        _buscadorYFiltros(),
        ..._fijosWidgets(),
        _titulo(
          'Días sueltos',
          accion: TextButton.icon(
            onPressed: (_abierto && !_guardando) ? _abrirBuscador : null,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Añadir ocasional'),
          ),
        ),
        if (_sueltos.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Text('Nadie de día suelto este día.',
                style: AppTextStyle.getOutfit400(
                    textSize: 13, textColor: AppColors.greyColor)),
          )
        else
          ..._sueltos.map((f) => _filaCompacta(f, mostrarClase: true)),
        _titulo('Guardería'),
        if (_guarderia.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Text('Sin niños de guardería este día.',
                style: AppTextStyle.getOutfit400(
                    textSize: 13, textColor: AppColors.greyColor)),
          )
        else
          ..._porClase(_guarderia),
      ],
    );
  }

  // ---- Fijos: buscador, filtros y clases plegables ---------------------------

  bool get _buscando => _busqueda.trim().length >= 2 || _filtro != _Filtro.todos;

  bool _coincide(_Fila f) {
    final palabras = _busqueda
        .trim()
        .split(RegExp(r'\s+'))
        .map(_claveBusqueda)
        .where((p) => p.isNotEmpty);
    final nombre = _claveBusqueda(f.nombre);
    return palabras.every(nombre.contains);
  }

  bool _visible(_Fila f) {
    if (_busqueda.trim().length >= 2 && !_coincide(f)) return false;
    switch (_filtro) {
      case _Filtro.noAsisten:
        return !f.asiste;
      case _Filtro.cambios:
        return f.hayCambio;
      case _Filtro.todos:
        return true;
    }
  }

  Widget _buscadorYFiltros() {
    Widget chip(String texto, _Filtro valor) => ChoiceChip(
          label: Text(texto),
          selected: _filtro == valor,
          onSelected: (_) => setState(() => _filtro = valor),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _buscadorCtrl,
            onChanged: (t) => setState(() => _busqueda = t),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _busqueda.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _buscadorCtrl.clear();
                        setState(() => _busqueda = '');
                      },
                    ),
              hintText: 'Buscar alumno en todas las clases',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              isDense: true,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              chip('Todos', _Filtro.todos),
              chip('No asisten', _Filtro.noAsisten),
              chip('Con cambios', _Filtro.cambios),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cabeceraPlegable(
      {required String clase,
      required int asisten,
      required int total,
      required int ausentes,
      required int cambios,
      required bool abierta,
      required VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        color: AppColors.primary.withValues(alpha: 0.08),
        child: Row(
          children: [
            Icon(abierta ? Icons.expand_more : Icons.chevron_right,
                size: 20, color: AppColors.primary),
            const SizedBox(width: 4),
            Expanded(
              child: Text('$clase  ·  $asisten de $total',
                  style: AppTextStyle.getOutfit600(
                      textSize: 13, textColor: AppColors.primary)),
            ),
            if (cambios > 0) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('$cambios ${cambios == 1 ? 'cambio' : 'cambios'}',
                    style: AppTextStyle.getOutfit500(
                        textSize: 11, textColor: AppColors.primary)),
              ),
              const SizedBox(width: 6),
            ],
            if (ausentes > 0)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('$ausentes ${ausentes == 1 ? 'ausente' : 'ausentes'}',
                    style: AppTextStyle.getOutfit500(
                        textSize: 11, textColor: Colors.deepOrange)),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _fijosWidgets() {
    final out = <Widget>[];
    int i = 0;
    while (i < _fijos.length) {
      final cid = _fijos[i].cid;
      int j = i;
      while (j < _fijos.length && _fijos[j].cid == cid) {
        j++;
      }
      final grupo = _fijos.sublist(i, j);
      i = j;

      final visibles = grupo.where(_visible).toList();
      if (_buscando && visibles.isEmpty) continue;

      final asisten = grupo.where((f) => f.asiste).length;
      final cambios = grupo.where((f) => f.hayCambio).length;
      // Con búsqueda o filtro se abren todas las clases con resultados; si no, solo la elegida
      final abierta = _buscando || _claseAbierta == cid;

      out.add(_cabeceraPlegable(
        clase: grupo.first.clase,
        asisten: asisten,
        total: grupo.length,
        ausentes: grupo.length - asisten,
        cambios: cambios,
        abierta: abierta,
        onTap: _buscando
            ? null
            : () => setState(() => _claseAbierta = abierta ? null : cid),
      ));
      if (abierta) {
        out.addAll(visibles.map((f) => _filaCompacta(f, mostrarClase: _buscando)));
      }
    }
    if (out.isEmpty) {
      out.add(Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Text(_buscando ? 'Sin resultados.' : 'Sin alumnos fijos este día.',
            style: AppTextStyle.getOutfit400(
                textSize: 13, textColor: AppColors.greyColor)),
      ));
    }
    return out;
  }

  /// Fila de una línea (dos o tres si hay datos): para fijos y días sueltos.
  Widget _filaCompacta(_Fila f, {required bool mostrarClase}) {
    final editable = _abierto && !f.facturado && !_guardando;
    final subtitulo = <String>[
      if (mostrarClase) f.clase,
      if (f.nuevo) 'Nuevo, sin guardar',
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 5, 6, 5),
      decoration: BoxDecoration(
        color: f.hayCambio ? AppColors.primary.withValues(alpha: 0.07) : null,
        border: Border(
            bottom: BorderSide(
                color: AppColors.greyColor.withValues(alpha: 0.2))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(f.nombre,
                    style: AppTextStyle.getOutfit500(
                        textSize: 14, textColor: AppColors.secondary)),
                if (subtitulo.isNotEmpty)
                  Text(subtitulo,
                      style: AppTextStyle.getOutfit400(
                          textSize: 12, textColor: AppColors.greyColor)),
                if (f.enviadoPor.isNotEmpty)
                  Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: f.color),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(f.enviadoPor,
                            style: AppTextStyle.getOutfit400(
                                textSize: 11, textColor: f.color)),
                      ),
                    ],
                  ),
                if (f.facturado)
                  Text('Facturado: no se puede cambiar',
                      style: AppTextStyle.getOutfit500(
                          textSize: 11, textColor: Colors.orange)),
              ],
            ),
          ),
          Switch(
            value: f.asiste,
            activeThumbColor: AppColors.green,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onChanged: editable ? (v) => _cambiarAsistencia(f, v) : null,
          ),
        ],
      ),
    );
  }

  Widget _barraGuardar() {
    final n = _pendientes;
    final puede = n > 0 && _abierto && !_guardando;
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        decoration: BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: puede ? _guardar : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: _guardando
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: AppColors.white))
              : Text(
                  n == 0
                      ? 'Guardar'
                      : 'Guardar $n ${n == 1 ? 'cambio' : 'cambios'}',
                  style: AppTextStyle.getOutfit600(
                      textSize: 16, textColor: AppColors.white)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        _fechaBarra(),
        const SizedBox(height: 4),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _recargar,
            child: _contenido(),
          ),
        ),
        if (!_cargando && !_sinServicio && _error.isEmpty) _barraGuardar(),
      ],
    );
  }
}
