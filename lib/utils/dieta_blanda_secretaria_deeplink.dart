import 'package:colegia_atenea/main.dart';
import 'package:colegia_atenea/views/screens/comedor_secretaria_screen.dart';
import 'package:get/get.dart';

/// Si hay un aviso de dieta blanda pendiente (viene de una notificación a
/// Secretaría), lo consume y abre Comedor en la pestaña «Dieta blanda».
/// Devuelve true si ha abierto la pantalla.
bool abrirDietasBlandasSecretariaSiPendiente() {
  if (pendingDeepLink.value != 'dieta_blanda') return false;
  pendingDeepLink.value = '';
  pendingTutoriaAccion.value = '';
  Get.to(() => const ComedorSecretariaScreen(pestanaInicial: 2));
  return true;
}
