import 'package:colegia_atenea/controllers/assistant_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../screens/jornada_screen.dart';
import 'comedor_guarderia_screen.dart';

/// Barra de navegación inferior del módulo de Asistencia.
/// La pestaña marcada es la que indica el controlador. Mi jornada y Comedor
/// no son pestañas: abren su propia pantalla, igual que desde el menú lateral.
class AssistantBottomBar extends StatelessWidget {
  const AssistantBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
            topRight: Radius.circular(30), topLeft: Radius.circular(30)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30.0),
          topRight: Radius.circular(30.0),
        ),
        child: Consumer<AssistantController>(
            builder: (context, assistantController, child) {
          return BottomNavigationBar(
            backgroundColor: Colors.white,
            onTap: (index) {
              if (index < 4) {
                assistantController.setCurrentBottomIndexSelected(
                    currentBottomIndexSelected: index);
              } else if (index == 4 && assistantController.tieneJornada) {
                Get.to(() => const JornadaScreen());
              } else {
                Get.to(() => const ComedorGuarderiaScreen());
              }
            },
            currentIndex: assistantController.currentBottomIndexSelected,
            items: [
              BottomNavigationBarItem(
                  icon: SvgPicture.asset(
                    AppImages.asDashboard,
                    colorFilter: ColorFilter.mode(
                        AppColors.greyColor, BlendMode.srcIn),
                  ),
                  label: 'Dashboard',
                  activeIcon: SvgPicture.asset(AppImages.asDashBoardActive)),
              BottomNavigationBarItem(
                icon: SvgPicture.asset(
                  AppImages.asClasses,
                  colorFilter: ColorFilter.mode(
                      AppColors.greyColor, BlendMode.srcIn),
                ),
                label: 'classes',
                activeIcon: SvgPicture.asset(AppImages.asClassesActive),
              ),
              BottomNavigationBarItem(
                icon: SvgPicture.asset(
                  AppImages.message,
                  width: 25,
                  height: 25,
                  colorFilter: ColorFilter.mode(
                      AppColors.greyColor, BlendMode.srcIn),
                ),
                label: 'communication',
                activeIcon: SvgPicture.asset(
                  AppImages.message,
                  width: 25,
                  height: 25,
                  colorFilter: const ColorFilter.mode(
                      AppColors.primary, BlendMode.srcIn),
                ),
              ),
              BottomNavigationBarItem(
                icon: Icon(
                  Icons.sticky_note_2_outlined,
                  size: 30,
                  color: AppColors.greyColor,
                ),
                label: 'send report communication',
                activeIcon: Icon(
                  Icons.sticky_note_2_outlined,
                  size: 30,
                  color: AppColors.primary,
                ),
              ),
              if (assistantController.tieneJornada)
                BottomNavigationBarItem(
                  icon: SvgPicture.asset(
                    AppImages.jornada,
                    width: 25,
                    height: 25,
                    colorFilter: const ColorFilter.mode(
                        AppColors.greyColor, BlendMode.srcIn),
                  ),
                  label: 'Mi jornada',
                ),
              const BottomNavigationBarItem(
                icon: Icon(
                  Icons.restaurant_menu,
                  size: 25,
                  color: AppColors.greyColor,
                ),
                label: 'Comedor',
              ),
            ],
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColors.primary,
            showSelectedLabels: false,
            showUnselectedLabels: false,
          );
        }),
      ),
    );
  }
}