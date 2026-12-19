import 'package:colegia_atenea/main.dart';
import 'package:colegia_atenea/views/screens/solicitudes_secretaria_screen.dart';
import 'package:get/get.dart';

/// Si hay un aviso de solicitud pendiente (viene de una notificación a
/// Secretaría), lo consume y abre la lista de solicitudes.
/// Devuelve true si ha abierto la pantalla.
bool abrirSolicitudesSecretariaSiPendiente() {
  if (pendingDeepLink.value != 'solicitudes_secretaria') return false;
  pendingDeepLink.value = '';
  Get.to(() => const SolicitudesSecretariaScreen());
  return true;
}
