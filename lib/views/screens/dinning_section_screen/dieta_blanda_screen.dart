import 'package:colegia_atenea/main.dart' show dietaBlandaRefrescar;
import 'package:colegia_atenea/models/dieta_blanda_model.dart';
import 'package:colegia_atenea/models/servicio_contratado_model.dart';
import 'package:colegia_atenea/services/api_class.dart';
import 'package:colegia_atenea/services/app_shared_preferences.dart';
import 'package:colegia_atenea/utils/app_colors.dart';
import 'package:colegia_atenea/utils/app_constants.dart';
import 'package:colegia_atenea/utils/app_textstyle.dart';
import 'package:colegia_atenea/views/custom_widgets/custom_loader.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' show Worker, ever;
import 'package:intl/intl.dart';

class DietaBlandaScreen extends StatefulWidget {
  // 0 = Solicitar, 1 = Mis solicitudes
  final int initialTabIndex;

  const DietaBlandaScreen({super.key, this.initialTabIndex = 0});

  @override
  State<DietaBlandaScreen> createState() => _DietaBlandaScreenState();
}

class _DietaBlandaScreenState extends State<DietaBlandaScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const int _kTabMisSolicitudes = 1;
  static const int _kMaxInformeBytes = 4 * 1024 * 1024;

  late TabController _tabController;
  late final Worker _avisoRefresco;

  List<HijoSolicitudModel> hijos = [];
  List<SolicitudDietaBlandaModel> solicitudes = [];
  bool isLoadingHijos = true;
  bool isLoadingSolicitudes = true;
  bool isEnviando = false;

  HijoSolicitudModel? hijoSeleccionado;
  late DateTime fechaSeleccionada;
  String? adjuntoPath;
  String adjuntoNombre = '';
  final TextEditingController _notaCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    fechaSeleccionada = _hoy();
    _tabController = TabController(
        length: 2, vsync: this, initialIndex: widget.initialTabIndex);
    WidgetsBinding.instance.addObserver(this);
    _loadHijos();
    _loadSolicitudes();
    // Aviso de dieta blanda tocado con esta pantalla ya abierta: recarga la lista
    _avisoRefresco = ever(dietaBlandaRefrescar, (_) {
      if (!mounted) return;
      _tabController.animateTo(_kTabMisSolicitudes);
      _loadSolicitudes();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _avisoRefresco.dispose();
    _tabController.dispose();
    _notaCtrl.dispose();
    super.dispose();
  }

  // Al volver a la app, la lista se recarga para mostrar los cambios del colegio
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _loadSolicitudes();
    }
  }

  DateTime _hoy() {
    final DateTime ahora = DateTime.now();
    return DateTime(ahora.year, ahora.month, ahora.day);
  }

  Future<void> _loadHijos() async {
    try {
      final token = AppSharedPreferences.getBasicAthToken() ?? '';
      final userdata = AppSharedPreferences.getUserData();

      final response = await ApiClass().getSolicitudesMisHijos(
        token: token,
        cookie: userdata?.cookies ?? '',
        parentWpUsrId: userdata?.parentWpUsrId ?? '',
      );

      if (!mounted) return;
      if (response['status'] == true) {
        final datos =
            MisHijosSolicitudResponseModel.fromJson(response['data'] ?? {});
        setState(() {
          hijos = datos.hijos;
          hijoSeleccionado = hijos.isNotEmpty ? hijos.first : null;
          isLoadingHijos = false;
        });
      } else {
        setState(() => isLoadingHijos = false);
      }
    } catch (e) {
      if (mounted) setState(() => isLoadingHijos = false);
    }
  }

  Future<void> _loadSolicitudes() async {
    try {
      final token = AppSharedPreferences.getBasicAthToken() ?? '';
      final userdata = AppSharedPreferences.getUserData();

      final response = await ApiClass().getDietaBlandaMias(
        token: token,
        cookie: userdata?.cookies ?? '',
      );

      if (!mounted) return;
      if (response['status'] == true) {
        final List data = response['data'] ?? [];
        setState(() {
          solicitudes =
              data.map((e) => SolicitudDietaBlandaModel.fromJson(e)).toList();
          isLoadingSolicitudes = false;
        });
      } else {
        setState(() => isLoadingSolicitudes = false);
        AppConstants.showCustomToast(
            status: false,
            message: (response['Message'] ?? response['message'] ?? '')
                .toString());
      }
    } catch (e) {
      if (mounted) setState(() => isLoadingSolicitudes = false);
    }
  }

  Future<void> _elegirFecha() async {
    final DateTime hoy = _hoy();
    final DateTime? fecha = await showDatePicker(
      context: context,
      initialDate: fechaSeleccionada,
      firstDate: hoy,
      lastDate: DateTime(hoy.year + 1, hoy.month, hoy.day),
      locale: const Locale('es', 'ES'),
    );
    if (fecha != null) {
      setState(() => fechaSeleccionada = fecha);
    }
  }

  Future<void> _elegirInforme() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result == null || result.files.single.path == null) return;
    final PlatformFile archivo = result.files.single;
    if (archivo.size > _kMaxInformeBytes) {
      AppConstants.showCustomToast(
          status: false,
          message: 'El archivo es demasiado grande (máximo 4 MB).');
      return;
    }
    setState(() {
      adjuntoPath = archivo.path;
      adjuntoNombre = archivo.name;
    });
  }

  Future<bool> _confirmar(String titulo, String texto, String textoBoton) async {
    final bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          titulo,
          style: AppTextStyle.getOutfit600(
              textSize: 17, textColor: AppColors.secondary),
        ),
        content: Text(
          texto,
          style: AppTextStyle.getOutfit400(
              textSize: 14, textColor: AppColors.secondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancelar',
                style: AppTextStyle.getOutfit400(
                    textSize: 14, textColor: AppColors.secondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(textoBoton,
                style: AppTextStyle.getOutfit600(
                    textSize: 14, textColor: AppColors.primary)),
          ),
        ],
      ),
    );
    return confirmar == true;
  }

  Future<void> _enviarSolicitud() async {
    if (hijoSeleccionado == null) {
      AppConstants.showCustomToast(
          status: false, message: 'Elige a tu hijo o hija.');
      return;
    }
    if (adjuntoPath == null) {
      AppConstants.showCustomToast(
          status: false, message: 'Adjunta el informe médico.');
      return;
    }

    FocusScope.of(context).unfocus();
    final bool confirmado = await _confirmar(
      'Confirmar solicitud',
      'Vas a solicitar dieta blanda para ${hijoSeleccionado!.nombre} '
          'el ${_fechaCorta(fechaSeleccionada)}. ¿Confirmas?',
      'Confirmar',
    );
    if (!confirmado) return;

    setState(() => isEnviando = true);

    try {
      final token = AppSharedPreferences.getBasicAthToken() ?? '';
      final userdata = AppSharedPreferences.getUserData();
      final String dia = DateFormat('yyyy-MM-dd').format(fechaSeleccionada);

      final response = await ApiClass().postDietaBlandaEnviar(
        token: token,
        cookie: userdata?.cookies ?? '',
        campos: {
          'student_id': hijoSeleccionado!.wpUsrId.toString(),
          'desde': dia,
          'hasta': dia,
          'nota': _notaCtrl.text.trim(),
        },
        adjuntoPath: adjuntoPath!,
      );

      if (!mounted) return;
      setState(() => isEnviando = false);

      if (response['status'] == true) {
        final int asistencia =
            int.tryParse('${response['data']?['asistencia'] ?? 0}') ?? 0;
        AppConstants.showCustomToast(
            status: true,
            message: asistencia > 0
                ? 'Solicitud enviada. También se ha registrado su asistencia al comedor ese día.'
                : 'Solicitud enviada.');
        setState(() {
          adjuntoPath = null;
          adjuntoNombre = '';
          _notaCtrl.clear();
          isLoadingSolicitudes = true;
        });
        _loadSolicitudes();
        _tabController.animateTo(_kTabMisSolicitudes);
      } else {
        AppConstants.showCustomToast(
            status: false,
            message: (response['Message'] ?? response['message'] ?? '')
                .toString());
      }
    } catch (e) {
      if (mounted) setState(() => isEnviando = false);
    }
  }

  Future<void> _cancelarSolicitud(SolicitudDietaBlandaModel solicitud) async {
    final bool confirmado = await _confirmar(
      'Cancelar solicitud',
      'Vas a cancelar la solicitud de ${solicitud.nombre} del '
          '${_rangoFechas(solicitud)}. ¿Confirmas?',
      'Cancelar solicitud',
    );
    if (!confirmado) return;

    try {
      final token = AppSharedPreferences.getBasicAthToken() ?? '';
      final userdata = AppSharedPreferences.getUserData();

      final response = await ApiClass().postDietaBlandaCancelar(
        token: token,
        cookie: userdata?.cookies ?? '',
        id: solicitud.id.toString(),
      );

      if (!mounted) return;
      AppConstants.showCustomToast(
          status: response['status'] == true,
          message: (response['Message'] ?? response['message'] ?? '')
              .toString());
      setState(() => isLoadingSolicitudes = true);
      _loadSolicitudes();
    } catch (e) {
      if (mounted) setState(() => isLoadingSolicitudes = false);
    }
  }

  String _fechaCorta(DateTime fecha) => DateFormat('dd/MM/yyyy').format(fecha);

  String _formatDate(String yyyyMmDd) {
    final List<String> partes = yyyyMmDd.split('-');
    if (partes.length != 3) return yyyyMmDd;
    return '${partes[2]}/${partes[1]}/${partes[0]}';
  }

  String _rangoFechas(SolicitudDietaBlandaModel solicitud) {
    if (solicitud.desde == solicitud.hasta) {
      return _formatDate(solicitud.desde);
    }
    return '${_formatDate(solicitud.desde)} - ${_formatDate(solicitud.hasta)}';
  }

  Color _colorForEstado(String estado) {
    switch (estado) {
      case 'confirmada':
        return Colors.green;
      case 'pendiente':
        return Colors.orange;
      case 'rechazada':
        return AppColors.red;
      default:
        return Colors.grey;
    }
  }

  String _labelForEstado(String estado) {
    switch (estado) {
      case 'pendiente':
        return 'Pendiente';
      case 'confirmada':
        return 'Confirmada';
      case 'retirada':
        return 'Retirada por el colegio';
      case 'rechazada':
        return 'Rechazada';
      default:
        return estado;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 50),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back_ios,
                            color: AppColors.white, size: 22),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Dieta blanda',
                        style: AppTextStyle.getOutfit600(
                            textSize: 22, textColor: AppColors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                TabBar(
                  controller: _tabController,
                  indicatorColor: AppColors.white,
                  labelColor: AppColors.white,
                  unselectedLabelColor: AppColors.white.withValues(alpha: 0.6),
                  labelStyle: AppTextStyle.getOutfit600(
                      textSize: 14, textColor: AppColors.white),
                  unselectedLabelStyle: AppTextStyle.getOutfit400(
                      textSize: 14, textColor: AppColors.white),
                  tabs: const [
                    Tab(text: 'Solicitar'),
                    Tab(text: 'Mis solicitudes'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSolicitarTab(),
                _buildMisSolicitudesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _decoracionTarjeta(Color borde) {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: borde, width: 1),
      boxShadow: [
        BoxShadow(
          color: AppColors.black.withValues(alpha: 0.05),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  Widget _etiqueta(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        texto,
        style: AppTextStyle.getOutfit600(
            textSize: 13, textColor: AppColors.secondary),
      ),
    );
  }

  Widget _buildSolicitarTab() {
    if (isLoadingHijos) {
      return const LoadingLayout();
    }
    if (hijos.isEmpty) {
      return Center(
        child: Text(
          'No hay alumnos asociados a tu cuenta',
          style: AppTextStyle.getOutfit400(
              textSize: 15,
              textColor: AppColors.secondary.withValues(alpha: 0.6)),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration:
              _decoracionTarjeta(AppColors.primary.withValues(alpha: 0.2)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _etiqueta('Alumno'),
              DropdownButton<HijoSolicitudModel>(
                isExpanded: true,
                value: hijoSeleccionado,
                items: hijos
                    .map((h) => DropdownMenuItem<HijoSolicitudModel>(
                          value: h,
                          child: Text(
                            h.claseNombre.isEmpty
                                ? h.nombre
                                : '${h.nombre} (${h.claseNombre})',
                            style: AppTextStyle.getOutfit400(
                                textSize: 14, textColor: AppColors.secondary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ))
                    .toList(),
                onChanged: (h) => setState(() => hijoSeleccionado = h),
              ),
              const SizedBox(height: 12),
              _etiqueta('Día'),
              InkWell(
                onTap: _elegirFecha,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppColors.secondary.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          color: AppColors.primary, size: 18),
                      const SizedBox(width: 10),
                      Text(
                        _fechaCorta(fechaSeleccionada),
                        style: AppTextStyle.getOutfit400(
                            textSize: 14, textColor: AppColors.secondary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _etiqueta('Nota para el colegio (opcional)'),
              TextField(
                controller: _notaCtrl,
                maxLength: 255,
                maxLines: 3,
                style: AppTextStyle.getOutfit400(
                    textSize: 14, textColor: AppColors.secondary),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 4),
              _etiqueta('Informe médico'),
              OutlinedButton.icon(
                onPressed: _elegirInforme,
                icon: const Icon(Icons.attach_file, color: AppColors.primary),
                label: Text(
                  adjuntoNombre.isEmpty ? 'Adjuntar informe' : adjuntoNombre,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.getOutfit400(
                      textSize: 14, textColor: AppColors.primary),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'PDF, JPG o PNG, máximo 4 MB. Para el mismo día, solo se admite hasta la hora tope del comedor.',
                style: AppTextStyle.getOutfit400(
                    textSize: 12,
                    textColor: AppColors.secondary.withValues(alpha: 0.6)),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isEnviando ? null : _enviarSolicitud,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: isEnviando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.white),
                        )
                      : Text(
                          'Enviar solicitud',
                          style: AppTextStyle.getOutfit600(
                              textSize: 15, textColor: AppColors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMisSolicitudesTab() {
    Widget contenido;
    if (isLoadingSolicitudes) {
      contenido = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: LoadingLayout()),
          ),
        ],
      );
    } else if (solicitudes.isEmpty) {
      contenido = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(
                'No has realizado ninguna solicitud',
                style: AppTextStyle.getOutfit400(
                    textSize: 15,
                    textColor: AppColors.secondary.withValues(alpha: 0.6)),
              ),
            ),
          ),
        ],
      );
    } else {
      contenido = ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
        itemCount: solicitudes.length,
        itemBuilder: (context, index) => _buildSolicitudCard(solicitudes[index]),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSolicitudes,
      color: AppColors.primary,
      child: contenido,
    );
  }

  Widget _buildSolicitudCard(SolicitudDietaBlandaModel solicitud) {
    final Color estadoColor = _colorForEstado(solicitud.estado);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: _decoracionTarjeta(estadoColor.withValues(alpha: 0.3)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        solicitud.nombre,
                        style: AppTextStyle.getOutfit600(
                            textSize: 15, textColor: AppColors.secondary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _rangoFechas(solicitud),
                        style: AppTextStyle.getOutfit400(
                            textSize: 13,
                            textColor:
                                AppColors.secondary.withValues(alpha: 0.7)),
                      ),
                      if (solicitud.estado == 'confirmada' &&
                          solicitud.total > 1) ...[
                        const SizedBox(height: 2),
                        Text(
                          '${solicitud.dias} de ${solicitud.total} días',
                          style: AppTextStyle.getOutfit400(
                              textSize: 12,
                              textColor:
                                  AppColors.secondary.withValues(alpha: 0.5)),
                        ),
                      ],
                      if (solicitud.nota.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          solicitud.nota,
                          style: AppTextStyle.getOutfit400(
                              textSize: 12,
                              textColor:
                                  AppColors.secondary.withValues(alpha: 0.5)),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: estadoColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _labelForEstado(solicitud.estado),
                    style: AppTextStyle.getOutfit600(
                        textSize: 11, textColor: estadoColor),
                  ),
                ),
              ],
            ),
            if (solicitud.estado == 'rechazada' &&
                solicitud.motivo.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                solicitud.motivo,
                style: AppTextStyle.getOutfit400(
                    textSize: 12, textColor: AppColors.red),
              ),
            ],
            if (solicitud.estado == 'pendiente') ...[
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _cancelarSolicitud(solicitud),
                  child: Text(
                    'Cancelar solicitud',
                    style: AppTextStyle.getOutfit600(
                        textSize: 13, textColor: AppColors.primary),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
