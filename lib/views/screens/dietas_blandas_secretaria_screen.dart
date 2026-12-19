import 'package:colegia_atenea/models/dieta_blanda_pendiente_model.dart';
import 'package:colegia_atenea/services/api_class.dart';
import 'package:colegia_atenea/services/app_shared_preferences.dart';
import 'package:colegia_atenea/utils/app_colors.dart';
import 'package:colegia_atenea/utils/app_constants.dart';
import 'package:colegia_atenea/utils/app_textstyle.dart';
import 'package:colegia_atenea/views/custom_widgets/custom_loader.dart';
import 'package:colegia_atenea/views/screens/dieta_blanda_pendiente_detalle_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Pestaña «Dieta blanda» de Comedor: solicitudes pendientes de revisar (perfil Secretaría).
class DietasBlandasSecretariaScreen extends StatefulWidget {
  const DietasBlandasSecretariaScreen({super.key, this.onCantidad});

  /// Avisa de cuántas solicitudes pendientes hay tras cada carga.
  final ValueChanged<int>? onCantidad;

  @override
  State<DietasBlandasSecretariaScreen> createState() =>
      _DietasBlandasSecretariaScreenState();
}

class _DietasBlandasSecretariaScreenState
    extends State<DietasBlandasSecretariaScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<DietaBlandaPendienteModel> _solicitudes = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final response = await ApiClass().getSecretariaDietaBlanda(
        token: AppSharedPreferences.getBasicAthToken() ?? '',
        cookie: AppSharedPreferences.getUserData()?.cookies ?? '',
      );
      if (!mounted) return;
      if (response['status'] == true) {
        final List data = response['data'] ?? [];
        setState(() {
          _solicitudes = data
              .map((e) => DietaBlandaPendienteModel.fromJson(
                  Map<String, dynamic>.from(e as Map)))
              .toList();
          _cargando = false;
        });
        widget.onCantidad?.call(_solicitudes.length);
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

  Future<void> _abrirDetalle(DietaBlandaPendienteModel s) async {
    final resuelta =
        await Get.to(() => DietaBlandaPendienteDetalleScreen(solicitud: s));
    if (resuelta == true) {
      setState(() => _cargando = true);
      _cargar();
    }
  }

  Widget _tarjeta(DietaBlandaPendienteModel s) {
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
              const Icon(Icons.restaurant_outlined,
                  color: Colors.orange, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.nombre,
                        style: AppTextStyle.getOutfit600(
                            textSize: 15, textColor: AppColors.secondary)),
                    if (s.clase.isNotEmpty)
                      Text(s.clase,
                          style: AppTextStyle.getOutfit400(
                              textSize: 13,
                              textColor:
                                  AppColors.secondary.withValues(alpha: 0.7))),
                    const SizedBox(height: 2),
                    Text('Dieta blanda · ${s.fechas}',
                        style: AppTextStyle.getOutfit500(
                            textSize: 13, textColor: AppColors.primary)),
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
    super.build(context);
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
    } else if (_solicitudes.isEmpty) {
      contenido = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text('No hay dietas blandas pendientes',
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
        itemCount: _solicitudes.length,
        itemBuilder: (context, index) => _tarjeta(_solicitudes[index]),
      );
    }

    return RefreshIndicator(
      onRefresh: _cargar,
      color: AppColors.primary,
      child: contenido,
    );
  }
}
