import 'package:colegia_atenea/services/api_class.dart';
import 'package:colegia_atenea/services/app_shared_preferences.dart';
import 'package:colegia_atenea/utils/app_colors.dart';
import 'package:colegia_atenea/utils/app_textstyle.dart';
import 'package:colegia_atenea/views/screens/dietas_blandas_secretaria_screen.dart';
import 'package:colegia_atenea/views/screens/dinning_section_screen/menu_screen.dart';
import 'package:colegia_atenea/views/screens/pedido_comedor_secretaria_screen.dart';
import 'package:colegia_atenea/views/screens/registro_comedor_secretaria_screen.dart';
import 'package:flutter/material.dart';

/// Comedor (perfil Secretaría): pestañas «Pedido de hoy», «Gestionar servicio», «Dieta blanda» y «Menú».
/// Misma cabecera con pestañas que Tutorías.
class ComedorSecretariaScreen extends StatefulWidget {
  const ComedorSecretariaScreen({super.key, this.pestanaInicial = 0});

  /// 0 = Pedido de hoy, 1 = Gestionar servicio, 2 = Dieta blanda, 3 = Menú.
  final int pestanaInicial;

  @override
  State<ComedorSecretariaScreen> createState() =>
      _ComedorSecretariaScreenState();
}

class _ComedorSecretariaScreenState extends State<ComedorSecretariaScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  // Se avisa a «Pedido de hoy» para que se recargue cuando se guarda en «Gestionar servicio»
  final ValueNotifier<int> _pedidoVersion = ValueNotifier<int>(0);
  int _dietasPendientes = 0;

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: 4, vsync: this, initialIndex: widget.pestanaInicial);
    _cargarContador();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pedidoVersion.dispose();
    super.dispose();
  }

  // Cuenta las dietas blandas pendientes para el aviso de la pestaña,
  // sin esperar a que se abra esa pestaña.
  Future<void> _cargarContador() async {
    try {
      final response = await ApiClass().getSecretariaDietaBlanda(
        token: AppSharedPreferences.getBasicAthToken() ?? '',
        cookie: AppSharedPreferences.getUserData()?.cookies ?? '',
      );
      if (!mounted || response['status'] != true) return;
      final List data = response['data'] ?? [];
      setState(() => _dietasPendientes = data.length);
    } catch (_) {
      // El aviso es solo informativo: si falla, la pestaña mostrará el error.
    }
  }

  void _actualizarContador(int cantidad) {
    if (mounted && cantidad != _dietasPendientes) {
      setState(() => _dietasPendientes = cantidad);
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
                        'Comedor',
                        style: AppTextStyle.getOutfit600(
                            textSize: 22, textColor: AppColors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  indicatorColor: AppColors.white,
                  labelColor: AppColors.white,
                  unselectedLabelColor: AppColors.white.withValues(alpha: 0.6),
                  labelStyle: AppTextStyle.getOutfit600(
                      textSize: 13, textColor: AppColors.white),
                  unselectedLabelStyle: AppTextStyle.getOutfit400(
                      textSize: 13, textColor: AppColors.white),
                  tabs: [
                    const Tab(text: 'Pedido de hoy'),
                    const Tab(text: 'Gestionar servicio'),
                    Tab(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Dieta blanda'),
                          if (_dietasPendientes > 0) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text('$_dietasPendientes',
                                  style: AppTextStyle.getOutfit700(
                                      textSize: 11,
                                      textColor: AppColors.white)),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Tab(text: 'Menú'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                PedidoComedorSecretariaScreen(recargar: _pedidoVersion),
                RegistroComedorSecretariaScreen(
                    onGuardado: () => _pedidoVersion.value++),
                DietasBlandasSecretariaScreen(onCantidad: _actualizarContador),
                const MenuScreen(embebida: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
