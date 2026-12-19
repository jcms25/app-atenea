import 'dart:convert';
import 'dart:io';

import 'package:colegia_atenea/models/dieta_blanda_pendiente_model.dart';
import 'package:colegia_atenea/services/api_class.dart';
import 'package:colegia_atenea/services/app_shared_preferences.dart';
import 'package:colegia_atenea/utils/app_colors.dart';
import 'package:colegia_atenea/utils/app_constants.dart';
import 'package:colegia_atenea/utils/app_textstyle.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

/// Detalle de una solicitud de dieta blanda pendiente: informe médico,
/// Confirmar y Rechazar (con motivo). Al resolverla se cierra devolviendo
/// true para que la lista se recargue.
class DietaBlandaPendienteDetalleScreen extends StatefulWidget {
  final DietaBlandaPendienteModel solicitud;

  const DietaBlandaPendienteDetalleScreen({super.key, required this.solicitud});

  @override
  State<DietaBlandaPendienteDetalleScreen> createState() =>
      _DietaBlandaPendienteDetalleScreenState();
}

class _DietaBlandaPendienteDetalleScreenState
    extends State<DietaBlandaPendienteDetalleScreen> {
  bool _enviando = false;
  bool _abriendoInforme = false;
  File? _informeTemporal;

  String get _token => AppSharedPreferences.getBasicAthToken() ?? '';
  String get _cookie => AppSharedPreferences.getUserData()?.cookies ?? '';

  @override
  void dispose() {
    _borrarInformeTemporal();
    super.dispose();
  }

  void _borrarInformeTemporal() {
    try {
      final f = _informeTemporal;
      if (f != null && f.existsSync()) f.deleteSync();
    } catch (_) {}
    _informeTemporal = null;
  }

  Future<void> _verInforme() async {
    final id = widget.solicitud.adjuntoId;
    if (id == null) return;
    setState(() => _abriendoInforme = true);
    try {
      final response = await ApiClass().getSecretariaDietaBlandaAdjunto(
          token: _token, cookie: _cookie, id: id);
      if (!mounted) return;
      if (response['status'] != true) {
        AppConstants.showCustomToast(
            status: false, message: response['Message']?.toString() ?? '');
      } else {
        final data = Map<String, dynamic>.from(response['data'] as Map);
        final bytes = base64Decode(data['contenido'].toString());
        final dir = await getTemporaryDirectory();
        final nombre = data['nombre']
            .toString()
            .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
        final archivo = File('${dir.path}/informe_${id}_$nombre');
        _borrarInformeTemporal();
        await archivo.writeAsBytes(bytes, flush: true);
        _informeTemporal = archivo;
        final r = await OpenFile.open(archivo.path);
        if (r.type != ResultType.done) {
          AppConstants.showCustomToast(
              status: false,
              message: 'No se pudo abrir el informe en este dispositivo.');
        }
      }
    } catch (e) {
      AppConstants.showCustomToast(status: false, message: '$e');
    }
    if (mounted) setState(() => _abriendoInforme = false);
  }

  Future<void> _resolver(String accion) async {
    String motivo = '';
    final bool confirmar = accion == 'confirmar';
    if (confirmar) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(
              '¿Confirmar la dieta blanda? Se creará para los días de la solicitud y se avisará a la familia.',
              style: AppTextStyle.getOutfit400(
                  textSize: 16, textColor: AppColors.secondary)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text('Cancelar',
                    style: AppTextStyle.getOutfit500(
                        textSize: 14, textColor: AppColors.secondary))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary, elevation: 0.0),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Confirmar',
                  style: AppTextStyle.getOutfit500(
                      textSize: 14, textColor: AppColors.white)),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    } else {
      final texto = await _pedirMotivo();
      if (texto == null || !mounted) return;
      motivo = texto;
    }

    setState(() => _enviando = true);
    try {
      final response = await ApiClass().postSecretariaDietaBlandaResolver(
        token: _token,
        cookie: _cookie,
        id: widget.solicitud.id,
        accion: accion,
        motivo: motivo,
      );
      if (!mounted) return;
      final bool ok = response['status'] == true;
      AppConstants.showCustomToast(
          status: ok, message: response['Message']?.toString() ?? '');
      if (ok) {
        Get.back(result: true);
        return;
      }
    } catch (e) {
      AppConstants.showCustomToast(status: false, message: '$e');
    }
    if (mounted) setState(() => _enviando = false);
  }

  /// Pide el motivo del rechazo (obligatorio, máximo 255). Devuelve null si se cancela.
  Future<String?> _pedirMotivo() {
    final controlador = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) {
        String? error;
        return StatefulBuilder(
          builder: (ctx, setStateDialogo) => AlertDialog(
            title: Text('Motivo del rechazo',
                style: AppTextStyle.getOutfit600(
                    textSize: 16, textColor: AppColors.secondary)),
            content: TextField(
              controller: controlador,
              maxLength: 255,
              maxLines: 3,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'La familia verá este motivo',
                errorText: error,
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text('Cancelar',
                      style: AppTextStyle.getOutfit500(
                          textSize: 14, textColor: AppColors.secondary))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red, elevation: 0.0),
                onPressed: () {
                  final t = controlador.text.trim();
                  if (t.isEmpty) {
                    setStateDialogo(() => error = 'Indica el motivo');
                    return;
                  }
                  Navigator.pop(ctx, t);
                },
                child: Text('Rechazar',
                    style: AppTextStyle.getOutfit500(
                        textSize: 14, textColor: AppColors.white)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _fila(String etiqueta, String valor) {
    if (valor.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(etiqueta,
                style: AppTextStyle.getOutfit400(
                    textSize: 14,
                    textColor: AppColors.secondary.withValues(alpha: 0.6))),
          ),
          Expanded(
            child: Text(valor,
                style: AppTextStyle.getOutfit500(
                    textSize: 14, textColor: AppColors.secondary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.solicitud;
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
                  child: Text('Dieta blanda',
                      style: AppTextStyle.getOutfit600(
                          textSize: 22, textColor: AppColors.white)),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('Pendiente',
                        style: AppTextStyle.getOutfit600(
                            textSize: 12, textColor: Colors.orange)),
                  ),
                  const SizedBox(height: 10),
                  _fila('Alumno', s.nombre),
                  _fila('Clase', s.clase),
                  _fila('Fecha', s.fechas),
                  _fila('Observaciones', s.nota),
                  _fila('Enviada', s.enviada),
                  const SizedBox(height: 14),
                  if (s.adjuntoId != null)
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 16),
                      ),
                      onPressed: _abriendoInforme ? null : _verInforme,
                      icon: _abriendoInforme
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.description_outlined),
                      label: Text('Ver informe médico',
                          style: AppTextStyle.getOutfit600(
                              textSize: 14, textColor: AppColors.primary)),
                    ),
                  const SizedBox(height: 24),
                  if (_enviando)
                    const Center(child: CircularProgressIndicator())
                  else
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () => _resolver('rechazar'),
                            child: Text('Rechazar',
                                style: AppTextStyle.getOutfit600(
                                    textSize: 15, textColor: Colors.red)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              elevation: 0.0,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () => _resolver('confirmar'),
                            child: Text('Confirmar',
                                style: AppTextStyle.getOutfit600(
                                    textSize: 15, textColor: AppColors.white)),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
