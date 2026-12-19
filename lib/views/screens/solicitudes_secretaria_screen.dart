import 'package:colegia_atenea/models/solicitud_secretaria_model.dart';
import 'package:colegia_atenea/services/api_class.dart';
import 'package:colegia_atenea/services/app_shared_preferences.dart';
import 'package:colegia_atenea/utils/app_colors.dart';
import 'package:colegia_atenea/utils/app_constants.dart';
import 'package:colegia_atenea/utils/app_textstyle.dart';
import 'package:colegia_atenea/views/custom_widgets/custom_loader.dart';
import 'package:colegia_atenea/views/screens/solicitud_secretaria_detalle_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Solicitudes de servicios pendientes de revisar (perfil Secretaría).
class SolicitudesSecretariaScreen extends StatefulWidget {
  const SolicitudesSecretariaScreen({super.key});

  @override
  State<SolicitudesSecretariaScreen> createState() =>
      _SolicitudesSecretariaScreenState();
}

class _SolicitudesSecretariaScreenState
    extends State<SolicitudesSecretariaScreen> {
  List<SolicitudSecretariaModel> _solicitudes = [];
  bool _cargando = true;
  // '' = todos los servicios; si no, el slug del formulario
  String _filtro = '';

  static const List<MapEntry<String, String>> _servicios = [
    MapEntry('comedor', 'Comedor'),
    MapEntry('aula_matinal', 'Aula Matinal'),
    MapEntry('gabinete', 'Gabinete'),
    MapEntry('extraescolares', 'Extraescolares'),
  ];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final response = await ApiClass().getSecretariaSolicitudes(
        token: AppSharedPreferences.getBasicAthToken() ?? '',
        cookie: AppSharedPreferences.getUserData()?.cookies ?? '',
      );
      if (!mounted) return;
      if (response['status'] == true) {
        final List data = response['data'] ?? [];
        setState(() {
          _solicitudes = data
              .map((e) => SolicitudSecretariaModel.fromJson(
                  Map<String, dynamic>.from(e as Map)))
              .toList();
          _cargando = false;
        });
      } else {
        setState(() => _cargando = false);
        AppConstants.showCustomToast(
            status: false, message: response['Message']?.toString() ?? '');
      }
    } catch (e) {
      if (mounted) setState(() => _cargando = false);
      AppConstants.showCustomToast(status: false, message: '$e');
    }
  }

  IconData _icono(String slug) {
    switch (slug) {
      case 'comedor':
        return Icons.restaurant_outlined;
      case 'aula_matinal':
        return Icons.wb_sunny_outlined;
      case 'gabinete':
        return Icons.psychology_outlined;
      case 'extraescolares':
        return Icons.school_outlined;
      default:
        return Icons.assignment_outlined;
    }
  }

  Future<void> _abrirDetalle(SolicitudSecretariaModel s) async {
    final resuelta =
        await Get.to(() => SolicitudSecretariaDetalleScreen(solicitud: s));
    if (resuelta == true) {
      setState(() => _cargando = true);
      _cargar();
    }
  }

  Widget _chip(String slug, String etiqueta) {
    final bool activo = _filtro == slug;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(etiqueta,
            style: AppTextStyle.getOutfit500(
                textSize: 13,
                textColor: activo ? AppColors.white : AppColors.secondary)),
        selected: activo,
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.white,
        showCheckmark: false,
        onSelected: (_) => setState(() => _filtro = slug),
      ),
    );
  }

  Widget _tarjeta(SolicitudSecretariaModel s) {
    return GestureDetector(
      onTap: () => _abrirDetalle(s),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(_icono(s.slug), color: Colors.orange, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.alumno,
                        style: AppTextStyle.getOutfit600(
                            textSize: 15, textColor: AppColors.secondary)),
                    if (s.clase.isNotEmpty)
                      Text(s.clase,
                          style: AppTextStyle.getOutfit400(
                              textSize: 13,
                              textColor:
                                  AppColors.secondary.withValues(alpha: 0.7))),
                    const SizedBox(height: 2),
                    Text(
                        s.actividad.isNotEmpty
                            ? '${s.servicio}: ${s.actividad}'
                            : s.servicio,
                        style: AppTextStyle.getOutfit500(
                            textSize: 13, textColor: AppColors.primary)),
                    const SizedBox(height: 2),
                    Text(
                        s.tipo.isNotEmpty ? '${s.tipo} · ${s.fecha}' : s.fecha,
                        style: AppTextStyle.getOutfit400(
                            textSize: 12,
                            textColor:
                                AppColors.secondary.withValues(alpha: 0.5))),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: AppColors.primary, size: 22),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lista = _filtro.isEmpty
        ? _solicitudes
        : _solicitudes.where((s) => s.slug == _filtro).toList();

    Widget contenido;
    if (_cargando) {
      contenido = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: LoadingLayout())),
        ],
      );
    } else if (lista.isEmpty) {
      contenido = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text('No hay solicitudes pendientes',
                  style: AppTextStyle.getOutfit400(
                      textSize: 15,
                      textColor: AppColors.secondary.withValues(alpha: 0.6))),
            ),
          ),
        ],
      );
    } else {
      contenido = ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
        itemCount: lista.length,
        itemBuilder: (context, index) => _tarjeta(lista[index]),
      );
    }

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
            padding: const EdgeInsets.fromLTRB(15, 50, 15, 16),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.arrow_back_ios,
                      color: AppColors.white, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Solicitudes',
                      style: AppTextStyle.getOutfit600(
                          textSize: 22, textColor: AppColors.white)),
                ),
                if (!_cargando && _solicitudes.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${_solicitudes.length}',
                        style: AppTextStyle.getOutfit600(
                            textSize: 13, textColor: AppColors.white)),
                  ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Row(
              children: [
                _chip('', 'Todas'),
                ..._servicios.map((e) => _chip(e.key, e.value)),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _cargar,
              color: AppColors.primary,
              child: contenido,
            ),
          ),
        ],
      ),
    );
  }
}
