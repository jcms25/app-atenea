import 'package:colegia_atenea/models/solicitud_secretaria_model.dart';
import 'package:colegia_atenea/services/api_class.dart';
import 'package:colegia_atenea/services/app_shared_preferences.dart';
import 'package:colegia_atenea/utils/app_colors.dart';
import 'package:colegia_atenea/utils/app_constants.dart';
import 'package:colegia_atenea/utils/app_textstyle.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Detalle de una solicitud pendiente, con Activar y Rechazar.
/// Al resolverla se cierra devolviendo true para que la lista se recargue.
class SolicitudSecretariaDetalleScreen extends StatefulWidget {
  final SolicitudSecretariaModel solicitud;

  const SolicitudSecretariaDetalleScreen({super.key, required this.solicitud});

  @override
  State<SolicitudSecretariaDetalleScreen> createState() =>
      _SolicitudSecretariaDetalleScreenState();
}

class _SolicitudSecretariaDetalleScreenState
    extends State<SolicitudSecretariaDetalleScreen> {
  bool _enviando = false;

  Future<void> _resolver(String accion) async {
    final bool activar = accion == 'activar';
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(
            activar
                ? '¿Activar esta solicitud? Se avisará a la familia.'
                : '¿Rechazar esta solicitud? Se avisará a la familia.',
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
                backgroundColor: activar ? AppColors.primary : Colors.red,
                elevation: 0.0),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(activar ? 'Activar' : 'Rechazar',
                style: AppTextStyle.getOutfit500(
                    textSize: 14, textColor: AppColors.white)),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    setState(() => _enviando = true);
    try {
      final response = await ApiClass().postSecretariaSolicitudResolver(
        token: AppSharedPreferences.getBasicAthToken() ?? '',
        cookie: AppSharedPreferences.getUserData()?.cookies ?? '',
        id: widget.solicitud.id,
        accion: accion,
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
                  child: Text('Solicitud de ${s.servicio}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.getOutfit600(
                          textSize: 20, textColor: AppColors.white)),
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
                  _fila('Alumno', s.alumno),
                  _fila('Clase', s.clase),
                  _fila('Servicio', s.servicio),
                  _fila('Actividad', s.actividad),
                  _fila('Tipo', s.tipo),
                  _fila('Fecha', s.fecha),
                  _fila('Presentada', s.origen == 'web' ? 'Desde la web' : 'Desde la app'),
                  const Divider(height: 28),
                  _fila('Familia', s.padre),
                  _fila('Teléfono', s.telefono),
                  _fila('Email', s.email),
                  _fila('IBAN', s.iban),
                  _fila('Firma', s.firma),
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
                            onPressed: () => _resolver('activar'),
                            child: Text('Activar',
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
