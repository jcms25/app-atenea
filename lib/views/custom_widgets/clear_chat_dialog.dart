import 'package:colegia_atenea/controllers/student_parent_teacher_controller.dart';
import 'package:colegia_atenea/utils/app_colors.dart';
import 'package:colegia_atenea/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Pide confirmación y vacía un chat o lo elimina de la lista ([remove]).
/// Solo afecta al usuario: la otra persona conserva los mensajes.
/// Devuelve true si se ha hecho.
Future<bool> confirmClearChat(
  BuildContext context, {
  required String chatType,
  required String chatId,
  required String chatName,
  required int lastMid,
  required bool remove,
}) async {
  final controller =
      Provider.of<StudentParentTeacherController>(context, listen: false);
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(remove ? "Eliminar chat" : "Vaciar conversación"),
      content: Text(
        "$chatName\n\nSolo cambia en tu cuenta. "
        "La otra persona conserva los mensajes.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text("Cancelar",
              style: TextStyle(color: AppColors.secondary)),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(remove ? "Eliminar" : "Vaciar",
              style: const TextStyle(color: AppColors.primary)),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;

  final bool done = await controller.clearChat(
    chatType: chatType,
    chatId: chatId,
    lastMid: lastMid,
    remove: remove,
  );
  if (!done) {
    AppConstants.showCustomToast(
        status: false,
        message: "No se ha podido completar. Inténtalo de nuevo.");
  }
  return done;
}
