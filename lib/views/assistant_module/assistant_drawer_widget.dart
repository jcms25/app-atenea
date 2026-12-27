import 'package:auto_size_text/auto_size_text.dart';
import 'package:colegia_atenea/controllers/assistant_controller.dart';
import 'package:colegia_atenea/controllers/student_parent_teacher_controller.dart';
import 'package:colegia_atenea/utils/app_constants.dart';
import 'package:colegia_atenea/utils/app_textstyle.dart';
import 'package:colegia_atenea/views/custom_widgets/log_out_dialogue.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import 'package:colegia_atenea/controllers/splash_login_controller.dart';
import 'package:colegia_atenea/services/app_shared_preferences.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../custom_widgets/custom_button_widget.dart';
import '../screens/configuracion_screen.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/jornada_screen.dart';
import '../screens/jornada_historial_screen.dart';
import '../screens/dinning_section_screen/menu_screen.dart';
import '../screens/store_screens/cart_page_screen.dart';
import '../screens/store_screens/coupons_screen.dart';
import '../screens/store_screens/my_data_screen.dart';
import '../screens/store_screens/order_history_list_screen.dart';
import '../screens/store_screens/products/product_list_screen.dart';
import '../screens/store_screens/products/sub_category_list_screen.dart';
import 'comedor_guarderia_screen.dart';

class AssistantDrawerWidget extends StatelessWidget {
  const AssistantDrawerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomRight: Radius.circular(30),
                  bottomLeft: Radius.circular(30),
                )),
            padding: const EdgeInsets.all(15),
            width: double.infinity,
            child: Consumer<AssistantController>(
              builder: (context, assistantController, child) {
                String profileImage = assistantController.assistant?.userImage ?? "";
                return GestureDetector(
                  onTap: () {
                    Get.to(() => EditProfileScreen(
                      roleType: RoleType.assistant,
                      assistantData: assistantController.assistant,
                      userdata: null,
                    ));
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 65,
                        width: 65,
                        child: profileImage.isEmpty
                            ? const CircleAvatar(
                          backgroundImage: AssetImage(AppImages.people),
                        )
                            : CircleAvatar(
                          radius: 16.0,
                          backgroundColor: AppColors.primary,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(65.0),
                            child: Image.network(
                              profileImage,
                              fit: BoxFit.cover,
                              height: 65,
                              width: 65,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "hello".tr,
                                style: AppTextStyle.getOutfit300(
                                    textSize: 16, textColor: AppColors.white),
                              ),
                              AutoSizeText(
                                  maxLines: 1,
                                  (assistantController.assistant?.firstName ?? "").isNotEmpty
                                      ? assistantController.assistant!.firstName!
                                      : assistantController.assistant?.displayName ?? "",
                                  style: AppTextStyle.getOutfit600(
                                      textSize: 14, textColor: AppColors.white))
                            ],
                          )),
                      const SizedBox(width: 10),
                      Image.asset(AppImages.whiteAppLogo, width: 50, height: 50)
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
          ...AppConstants.assistantDrawerAndBottomList.map((e) {
            return Consumer<AssistantController>(
              builder: (context, assistantController, child) {
                if (e.optionId == 4 && !assistantController.tieneJornada) {
                  return const SizedBox.shrink();
                }
                return AssistantDrawerItemWidget(
                  optionName: e.optionName,
                  optionId: e.optionId,
                  svgIconImage: e.optionIcon,
                  currentSelectedIndex: assistantController.currentBottomIndexSelected,
                  assistantController: assistantController,
                );
              },
            );
          }),
          // La Tienda solo se muestra si la asistenta la activa en Configuración
          if (AppSharedPreferences.getStoreSectionVisible())
            const AssistantStoreMenuWidget(),
          ListTile(
            visualDensity: const VisualDensity(vertical: -1),
            leading: const Icon(Icons.settings_outlined,
                color: AppColors.secondary, size: 25),
            title: Text('Configuración',
                style: AppTextStyle.getOutfit500(
                    textSize: 18, textColor: AppColors.secondary)),
            onTap: () {
              Navigator.pop(context);
              Get.to(() => const ConfiguracionScreen());
            },
          ),
                ],
              ),
            ),
          ),
          Consumer<AssistantController>(
            builder: (context, assistantController, child) {
              List<String> availableRoles = AppSharedPreferences.getAvailableRoles();
              if (availableRoles.length <= 1) return const SizedBox.shrink();
              String currentRole = AppSharedPreferences.getUserLoggedInRole() ?? '';
              List<String> otherRoles = availableRoles.where((r) => r != currentRole).toList();
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cambiar perfil',
                        style: AppTextStyle.getOutfit600(
                            textSize: 13, textColor: AppColors.primary)),
                    const SizedBox(height: 4),
                    ...otherRoles.map((role) {
                      String label = role == 'teacher'
                          ? 'Profesor'
                          : role == 'parent'
                              ? 'Padre/Madre'
                              : role == 'student'
                                  ? 'Alumno'
                                  : role == 'secretaria'
                                      ? 'Secretaría'
                                      : role == 'personal_no_docente'
                                          ? 'Personal no docente'
                                          : 'Asistencia';
                      IconData icon = role == 'teacher'
                          ? Icons.school
                          : role == 'parent'
                              ? Icons.family_restroom
                              : role == 'student'
                                  ? Icons.person
                                  : role == 'secretaria'
                                      ? Icons.badge
                                      : role == 'personal_no_docente'
                                          ? Icons.work
                                          : Icons.assignment_ind;
                      return GestureDetector(
                        onTap: () async {
                          Navigator.pop(context);
                          final splashController = Provider.of<SplashLoginController>(context, listen: false);
                          final studentParentTeacherController = Provider.of<StudentParentTeacherController>(context, listen: false);
                          await splashController.switchProfile(
                            newRole: role,
                            studentParentTeacherController: studentParentTeacherController,
                            assistantController: assistantController,
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(icon, color: AppColors.primary, size: 20),
                              const SizedBox(width: 8),
                              Text(label,
                                  style: AppTextStyle.getOutfit400(
                                      textSize: 16, textColor: AppColors.black)),
                            ],
                          ),
                        ),
                      );
                    }),
                    const Divider(),
                  ],
                ),
              );
            },
          ),
          CustomButtonWidget(
              buttonTitle: "logout".tr,
              suffixIcon: AppImages.loginArrow,
              margin: 10,
              onPressed: () {
                showDialog(
                    context: context,
                    builder: (context) {
                      return LogOutDialogue(currentLoggedInUserRole: 0);
                    });
              }),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final version = snapshot.hasData ? 'v${snapshot.data!.version}' : '';
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  version,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontFamily: 'Outfit',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class AssistantDrawerItemWidget extends StatelessWidget {
  final String optionName;
  final int optionId;
  final int currentSelectedIndex;
  final String? svgIconImage;
  final AssistantController assistantController;

  const AssistantDrawerItemWidget(
      {super.key,
      required this.optionName,
      required this.optionId,
      required this.currentSelectedIndex,
      this.svgIconImage,
      required this.assistantController});

  Widget _subopcion(String titulo, VoidCallback onTap) {
    return ListTile(
      visualDensity: const VisualDensity(vertical: -1),
      leading: const SizedBox.shrink(),
      title: Text(titulo,
          style: AppTextStyle.getOutfit500(
              textSize: 18, textColor: AppColors.secondary)),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (optionId == 4) {
      return ExpansionTile(
        visualDensity: const VisualDensity(vertical: -1),
        leading: SvgPicture.asset(
          svgIconImage ?? "",
          width: 25,
          height: 25,
          colorFilter:
              const ColorFilter.mode(AppColors.secondary, BlendMode.srcIn),
        ),
        collapsedIconColor: AppColors.secondary,
        iconColor: AppColors.secondary,
        title: Text(optionName,
            style: AppTextStyle.getOutfit500(
                textSize: 18, textColor: AppColors.secondary)),
        children: [
          _subopcion('Mi jornada de hoy', () {
            Get.back();
            Get.to(() => const JornadaScreen());
          }),
          _subopcion('Histórico de jornada', () {
            Get.back();
            Get.to(() => const JornadaHistorialScreen());
          }),
        ],
      );
    }
    if (optionId == 5) {
      return ExpansionTile(
        visualDensity: const VisualDensity(vertical: -1),
        leading: const Icon(Icons.restaurant_menu,
            color: AppColors.secondary, size: 25),
        collapsedIconColor: AppColors.secondary,
        iconColor: AppColors.secondary,
        title: Text(optionName,
            style: AppTextStyle.getOutfit500(
                textSize: 18, textColor: AppColors.secondary)),
        children: [
          _subopcion('Gestionar servicio', () {
            Get.back();
            Get.to(() => const ComedorGuarderiaScreen());
          }),
          _subopcion('Menú', () {
            Get.back();
            Get.to(() => const MenuScreen());
          }),
        ],
      );
    }
    return ListTile(
      visualDensity: const VisualDensity(vertical: -1),
      leading: SvgPicture.asset(
        svgIconImage ?? "",
        width: 25,
        height: 25,
        colorFilter:
            const ColorFilter.mode(AppColors.secondary, BlendMode.srcIn),
      ),
      onTap: () {
        Get.back();
        assistantController.setCurrentBottomIndexSelected(
            currentBottomIndexSelected: optionId);
      },
      title: Text(optionName,
          style: AppTextStyle.getOutfit500(
              textSize: 18, textColor: AppColors.secondary)),
    );
  }
}

/// Menú Tienda de la asistenta (mismas opciones que el de padres y profesores).
class AssistantStoreMenuWidget extends StatelessWidget {
  const AssistantStoreMenuWidget({super.key});

  Widget _opcion(String titulo, VoidCallback onTap) {
    return ListTile(
      visualDensity: const VisualDensity(vertical: -1),
      leading: const SizedBox.shrink(),
      title: Text(titulo,
          style: AppTextStyle.getOutfit500(
              textSize: 18, textColor: AppColors.secondary)),
      // El menú queda abierto debajo: al volver de la tienda se elige adónde ir.
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      visualDensity: const VisualDensity(vertical: -1),
      leading: SvgPicture.asset(
        AppImages.storeIcon,
        width: 25,
        height: 25,
        colorFilter:
            const ColorFilter.mode(AppColors.secondary, BlendMode.srcIn),
      ),
      collapsedIconColor: AppColors.secondary,
      iconColor: AppColors.secondary,
      title: Text('drawerOption11'.tr,
          style: AppTextStyle.getOutfit500(
              textSize: 18, textColor: AppColors.secondary)),
      children: [
        _opcion('subMenuDrawer14'.tr, () => Get.to(() => MyDataScreen())),
        _opcion('subMenuDrawer15'.tr,
            () => Get.to(() => OrderHistoryListScreen())),
        ExpansionTile(
          visualDensity: const VisualDensity(vertical: -1),
          tilePadding: const EdgeInsets.only(left: 72, right: 16),
          collapsedIconColor: AppColors.secondary,
          iconColor: AppColors.secondary,
          title: Text('subMenuDrawer16'.tr,
              style: AppTextStyle.getOutfit500(
                  textSize: 18, textColor: AppColors.secondary)),
          children: [
            _opcion('subMenuDrawer19'.tr,
                () => Get.to(() => SubCategoryListScreen(categoryName: 'Libros'))),
            _opcion(
                'subMenuDrawer20'.tr,
                () => Get.to(
                    () => SubCategoryListScreen(categoryName: 'Uniformes'))),
            _opcion(
                'subMenuDrawer21'.tr,
                () => Get.to(
                    () => SubCategoryListScreen(categoryName: 'Material'))),
            _opcion(
                'subMenuDrawer22'.tr,
                () => Get.to(() => ProductListScreen(
                    categoryId: '713', categoryName: 'Cuadernos'))),
            _opcion(
                'subMenuDrawer23'.tr,
                () => Get.to(() => ProductListScreen(
                    categoryId: '723', categoryName: 'Agenda'))),
            _opcion(
                'subMenuDrawer31'.tr,
                () => Get.to(() => ProductListScreen(
                    categoryId: '1308', categoryName: 'Reservas'))),
          ],
        ),
        _opcion('subMenuDrawer17'.tr, () => Get.to(() => CartPageScreen())),
        _opcion('subMenuDrawer18'.tr, () => Get.to(() => CouponsScreen())),
      ],
    );
  }
}
