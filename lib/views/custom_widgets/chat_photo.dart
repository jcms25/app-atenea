import 'package:cached_network_image/cached_network_image.dart';
import 'package:colegia_atenea/controllers/student_parent_teacher_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

// Devuelve true si el adjunto es una imagen que la app sabe mostrar.
bool isPhotoUrl(String url) {
  final String path = (Uri.tryParse(url)?.path ?? url).toLowerCase();
  return const ['.jpg', '.jpeg', '.png', '.gif', '.webp'].any(path.endsWith);
}

// Foto dentro de una burbuja del chat. Al tocarla se abre a pantalla
// completa; si no se puede cargar, se muestra [fallback].
class ChatPhoto extends StatelessWidget {
  final String url;
  final Widget fallback;

  const ChatPhoto({super.key, required this.url, required this.fallback});

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      memCacheWidth: 720,
      placeholder: (context, loadingUrl) => const SizedBox(
        width: 220,
        height: 160,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      errorWidget: (context, failedUrl, error) => fallback,
      imageBuilder: (context, image) => GestureDetector(
        onTap: () => Get.to(() => ChatPhotoScreen(url: url)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220, maxHeight: 280),
            child: Image(image: image, fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }
}

// Foto a pantalla completa, con zoom.
class ChatPhotoScreen extends StatelessWidget {
  final String url;

  const ChatPhotoScreen({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: "Abrir en el navegador",
            icon: const Icon(Icons.open_in_new),
            onPressed: () => Provider.of<StudentParentTeacherController>(
                    context,
                    listen: false)
                .openUrl(url: url),
          ),
        ],
      ),
      body: SafeArea(
        child: InteractiveViewer(
          maxScale: 5,
          child: SizedBox.expand(
            child: CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.contain,
              placeholder: (context, loadingUrl) => const Center(
                  child: CircularProgressIndicator(color: Colors.white)),
              errorWidget: (context, failedUrl, error) => const Center(
                child: Text("No se ha podido cargar la foto",
                    style: TextStyle(color: Colors.white)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
