//import 'package:auto_size_text/auto_size_text.dart';
import 'package:colegia_atenea/controllers/student_parent_teacher_controller.dart';
import 'package:colegia_atenea/models/login_model.dart';
import 'package:colegia_atenea/utils/app_colors.dart';
import 'package:colegia_atenea/utils/app_constants.dart';
import 'package:colegia_atenea/utils/app_textstyle.dart';
import 'package:colegia_atenea/views/assistant_module/assistant_communication_report_message_list_screen.dart';
import 'package:colegia_atenea/views/custom_widgets/ampa_badge_widget.dart';
import 'package:colegia_atenea/views/custom_widgets/custom_button_widget.dart';
import 'package:colegia_atenea/views/custom_widgets/log_out_dialogue.dart';
import 'package:colegia_atenea/views/screens/beca_libros_concedidos_screen.dart';
import 'package:colegia_atenea/views/screens/beca_libros_curso_screen.dart';
import 'package:colegia_atenea/views/screens/beca_resolucion_screen.dart';
import 'package:colegia_atenea/views/screens/child_communication_list_screen.dart';
import 'package:colegia_atenea/views/screens/class_menu_screens/evaluation_ini_screen.dart';
import 'package:colegia_atenea/views/screens/class_menu_screens/evaluation_screen.dart';
import 'package:colegia_atenea/views/screens/class_menu_screens/exam_list_screen.dart';
import 'package:colegia_atenea/views/screens/class_menu_screens/send_message_to_assistant_screen.dart';
import 'package:colegia_atenea/views/screens/class_menu_screens/student_list_screen.dart';
import 'package:colegia_atenea/views/screens/class_menu_screens/subject_list_screen.dart';
import 'package:colegia_atenea/views/screens/class_menu_screens/teacher_list_screen.dart';
import 'package:colegia_atenea/views/screens/class_menu_screens/transportation_screen.dart';
import 'package:colegia_atenea/views/screens/dinning_section_screen/dieta_blanda_screen.dart';
import 'package:colegia_atenea/views/screens/dinning_section_screen/manage_service_screen.dart';
import 'package:colegia_atenea/views/screens/dinning_section_screen/menu_screen.dart';
import 'package:colegia_atenea/views/screens/edit_profile_screen.dart';
import 'package:colegia_atenea/views/screens/store_screens/cart_page_screen.dart';
import 'package:colegia_atenea/views/screens/store_screens/my_data_screen.dart';
import 'package:colegia_atenea/views/screens/store_screens/order_history_list_screen.dart';
import 'package:colegia_atenea/views/screens/store_screens/products/product_list_screen.dart';
import 'package:colegia_atenea/views/screens/store_screens/products/sub_category_list_screen.dart';
import 'package:colegia_atenea/views/screens/teacher_screens/teacher_add_edit_marks_screen.dart';
import 'package:colegia_atenea/views/screens/teacher_screens/teacher_followed_up_screen.dart';
import 'package:colegia_atenea/views/screens/teacher_screens/teacher_evaluation_selector_screen.dart';
import 'package:colegia_atenea/views/screens/teacher_screens/teacher_parent_list_screen.dart';
import 'package:colegia_atenea/views/screens/teacher_screens/teacher_schedule_screen.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import 'package:colegia_atenea/controllers/assistant_controller.dart';
import 'package:colegia_atenea/controllers/splash_login_controller.dart';
import 'package:colegia_atenea/services/app_shared_preferences.dart';

import '../../utils/app_images.dart';
import '../screens/class_menu_screens/grade_screen.dart';
import '../screens/class_menu_screens/timetable_screen.dart';
import '../screens/store_screens/coupons_screen.dart';
import 'package:colegia_atenea/views/screens/class_menu_screens/classroom_events_screen.dart';

import 'package:colegia_atenea/views/screens/teacher_screens/teacher_student_search_screen.dart';
import 'package:colegia_atenea/views/screens/teacher_screens/teacher_locator_screen.dart';
import 'package:colegia_atenea/views/screens/autorizaciones_screen.dart';
import 'package:colegia_atenea/views/screens/autorizaciones_tutor_screen.dart';
import 'package:colegia_atenea/views/screens/tutorias_padre_screen.dart';
import 'package:colegia_atenea/views/screens/tutorias_profesor_screen.dart';
import 'package:colegia_atenea/views/screens/jornada_screen.dart';
import 'package:colegia_atenea/views/screens/jornada_historial_screen.dart';
import 'package:colegia_atenea/views/screens/servicios_contratados_screen.dart';
import 'package:colegia_atenea/views/screens/recibos_screen.dart';
import 'package:colegia_atenea/views/screens/solicitudes_screen.dart';
import 'package:colegia_atenea/views/screens/configuracion_screen.dart';

class CustomDrawerWidget extends StatelessWidget {
  final StudentParentTeacherController studentParentTeacherController;

  const CustomDrawerWidget(
      {super.key, required this.studentParentTeacherController});

  @override
  Widget build(BuildContext context) {
    RoleType? currentUserRole =
        studentParentTeacherController.currentLoggedInUserRole;
    if (currentUserRole == RoleType.parent ||
        currentUserRole == RoleType.teacher) {
      studentParentTeacherController.fetchTutoriasActivasCount();
    }
    String? profileImage = currentUserRole == RoleType.student
        ? studentParentTeacherController.userdata?.stuImage ?? ""
        : currentUserRole == RoleType.parent
            ? studentParentTeacherController.userdata?.parentImage ?? ""
            : studentParentTeacherController.userdata?.teacherImage ?? "";
    List<DrawerMenuOption> drawerListOption = _buildDrawerMenuOption(
        appController: studentParentTeacherController,
        roleType: currentUserRole);

    return Container(
      width: MediaQuery.sizeOf(context).width * 0.70,
      decoration: const BoxDecoration(color: AppColors.white),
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
            child: Consumer<StudentParentTeacherController>(
              builder: (context, studentParentTeacherController, child) {
                return GestureDetector(
                  onTap: () {
                    Get.to(() => EditProfileScreen(
                          userdata: studentParentTeacherController.userdata,
                          roleType: studentParentTeacherController
                              .currentLoggedInUserRole, assistantData: null,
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
                      const SizedBox(
                        width: 10,
                      ),
                      Expanded(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "hello".tr,
                            style: AppTextStyle.getOutfit300(
                                textSize: 16, textColor: AppColors.white),
                          ),
                            Text(
                              currentUserRole == RoleType.student
                                  ? studentParentTeacherController
                                          .userdata?.sFname ??
                                      "-"
                                  : currentUserRole == RoleType.parent
                                      ? studentParentTeacherController
                                              .userdata?.pFname ??
                                          "-"
                                      : studentParentTeacherController
                                              .userdata?.firstName ??
                                          "",
                              maxLines: 2,
                              style: AppTextStyle.getOutfit600(
                                  textSize: 14, textColor: AppColors.white)),
                              if (AmpaBadgeWidget.isAmpaParent)
                              const Padding(
                              padding: EdgeInsets.only(top: 4),
                              child: AmpaBadgeWidget(),
                            ),
                        ],
                      )),
                      // const Spacer(),
                      //const SizedBox(
                      //  width: 10,
                      //),
                      Image.asset(AppImages.whiteAppLogo, width: 50, height: 50)
                    ],
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              shrinkWrap: true,
              itemCount: drawerListOption.length + 1,
              itemBuilder: (context, index) {
                if (index == drawerListOption.length) {
                  return ListTile(
                    visualDensity: const VisualDensity(vertical: -1),
                    leading: const Icon(Icons.settings_outlined,
                        color: AppColors.secondary, size: 25),
                    title: Text('Configuración',
                        style: AppTextStyle.getOutfit500(
                            textSize: 18, textColor: AppColors.secondary)),
                    onTap: () {
                      AppConstants.mainScreenKey.currentState?.closeDrawer();
                      Get.to(() => const ConfiguracionScreen());
                    },
                  );
                }
                return _buildListOfDrawerOption(drawerListOption[index]);
              },
            ),
          ),
          Column(
            children: [
              Consumer<StudentParentTeacherController>(
                builder: (context,studentParentTeacherController,child){
                  return Visibility(
                      visible: studentParentTeacherController.currentLoggedInUserRole == RoleType.parent,
                      child: GestureDetector(
                    onTap: () async{
                      studentParentTeacherController.openUrl(url: AppConstants.ampaProfile);
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Image.asset(
                            AppImages.ampaIcon,
                            width: 40,
                            height: 40,
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          Text(
                            "AMPA",
                            style: AppTextStyle.getOutfit400(textSize: 20, textColor: AppColors.black),
                          )
                        ],
                      ),
                    ),
                  ));
                },
              ),
              Consumer<StudentParentTeacherController>(
                builder: (context, studentParentTeacherController, child) {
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
                              final assistantController = Provider.of<AssistantController>(context, listen: false);
                              final splashController = Provider.of<SplashLoginController>(context, listen: false);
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
                          return LogOutDialogue(
                              currentLoggedInUserRole:
                                  studentParentTeacherController
                                              .currentLoggedInUserRole ==
                                          RoleType.assistant
                                      ? 0
                                      : 1);
                        });
                  }),
              FutureBuilder<PackageInfo>(
                future: PackageInfo.fromPlatform(),
                builder: (context, snapshot) {
                  final version = snapshot.hasData
                      ? 'v${snapshot.data!.version}'
                      : '';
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
          )
        ],
      ),
    );
  }

  List<DrawerMenuOption> _buildDrawerMenuOption(
      {required StudentParentTeacherController? appController,
      required RoleType? roleType}) {
    List<DrawerMenuOption> drawerMenuOptionList = [];
    if (roleType == RoleType.student) {
      for (var e in AppConstants.drawerListStudent) {
        DrawerMenuOption drawerMenuOption = DrawerMenuOption.fromJson(e);
        if (drawerMenuOption.name == 'drawerOption3'.tr) {
          drawerMenuOption.subMenu ??= [
            DrawerMenuOption(
                name: appController?.userdata?.className ?? "",
                subMenu: buildSubMenu(
                    classId: appController?.userdata?.classId ?? "",
                    studentId: appController?.userdata?.wpUsrId ?? "",
                    className: appController?.userdata?.className ?? "",
                    studentName: appController?.userdata?.sFname ?? "",
                    roleType: RoleType.student))
          ];
        }
        if (drawerMenuOption.name == 'drawerOption10'.tr) {
          drawerMenuOption.subMenu ??= buildSubMenu(
              classId: "",
              studentId: "",
              className: "",
              studentName: "",
              roleType: roleType,
              teacherDrawerMenuName: 'drawerOption10'.tr);
        }

        drawerMenuOptionList.add(drawerMenuOption);
      }
    } else if (roleType == RoleType.teacher) {
      for (var e in AppConstants.drawerListTeacher) {
        DrawerMenuOption drawerMenuOption = DrawerMenuOption.fromJson(e);
        if (drawerMenuOption.name == 'drawerOption8'.tr ||
            drawerMenuOption.name == 'drawerOption9'.tr ||
            drawerMenuOption.name == 'drawerOption10'.tr ||
            drawerMenuOption.name == 'Utilidades') {
          if (drawerMenuOption.subMenu == null) {
            if (drawerMenuOption.name == 'drawerOption8'.tr) {
              //classes sub menu build
              drawerMenuOption.subMenu = buildSubMenu(
                  classId: "",
                  studentId: "",
                  className: "",
                  studentName: "",
                  roleType: RoleType.teacher,
                  teacherDrawerMenuName: 'drawerOption8'.tr);
            } else if (drawerMenuOption.name == 'drawerOption9'.tr) {
              //teaching management sub menu build
              drawerMenuOption.subMenu = buildSubMenu(
                  classId: "",
                  studentId: "",
                  className: "",
                  studentName: "",
                  roleType: RoleType.teacher,
                  teacherDrawerMenuName: 'drawerOption9'.tr);
            } else if (drawerMenuOption.name == 'drawerOption10'.tr) {
              //dinning sub menu build
              drawerMenuOption.subMenu = buildSubMenu(
                  classId: "",
                  studentId: "",
                  className: "",
                  studentName: "",
                  roleType: RoleType.teacher,
                  teacherDrawerMenuName: 'drawerOption10'.tr);
            } else {
              //utilities sub menu build
              drawerMenuOption.subMenu = buildSubMenu(
                  classId: "",
                  studentId: "",
                  className: "",
                  studentName: "",
                  roleType: RoleType.teacher,
                  teacherDrawerMenuName: 'Utilidades');
            }
          }
        }
        // La pestaña Tienda del profesor solo se muestra si la activa en Configuración
        if (drawerMenuOption.name == 'drawerOption11'.tr) {
          if (!AppSharedPreferences.getStoreSectionVisible()) {
            continue;
          }
          drawerMenuOption.subMenu ??= _buildStoreSubMenu(roleType);
        }
        // La pestaña Mi jornada solo se muestra si el profesor tiene asignaciones vigentes
        if (drawerMenuOption.name == 'Mi jornada' &&
            !(appController?.tieneJornada ?? false)) {
          continue;
        }
        // La pestaña Autorizaciones solo se muestra si el profesor es tutor de un grupo
        if (drawerMenuOption.name == 'drawerOption13'.tr &&
            !(appController?.esTutor ?? false)) {
          continue;
        }
        if (drawerMenuOption.name == 'Mi jornada') {
          drawerMenuOption.subMenu = [
            DrawerMenuOption(name: 'Mi jornada de hoy'),
            DrawerMenuOption(name: 'Histórico de jornada'),
          ];
        }
        drawerMenuOptionList.add(drawerMenuOption);
      }
    } else {
      for (var e in AppConstants.drawerListParent) {
        DrawerMenuOption drawerMenuOption = DrawerMenuOption.fromJson(e);
        if (drawerMenuOption.name == 'drawerOption7'.tr) {
          if (drawerMenuOption.subMenu == null) {
            List<DrawerMenuOption> tempList = [];
            List<StudentData> studentData =
                appController?.userdata?.studentData ?? [];
            for (var student in studentData) {
              tempList.add(DrawerMenuOption(
                name:
                    "${student.sFname}\t${student.sLname}\t(${student.className})",
                icon: AppImages.people,
                subMenu: student.showAssistant == "0"
                    ? buildSubMenu(
                        classId: student.classId ?? "",
                        studentId: student.wpUsrId ?? "",
                        className: student.className ?? "",
                        studentName: student.sFname ?? "",
                        roleType: RoleType.parent)
                    : buildSubMenu(
                        classId: '',
                        studentId: '',
                        isShowAssistant: "1",
                        className: '',
                        studentName: '',
                        roleType: null),
              ));
            }
            drawerMenuOption.subMenu = tempList;
          }
        }
        if (drawerMenuOption.name == 'drawerOption10'.tr) {
          drawerMenuOption.subMenu ??= buildSubMenu(
              classId: "",
              studentId: "",
              className: "",
              studentName: "",
              roleType: roleType,
              teacherDrawerMenuName: 'drawerOption10'.tr);
        }
        if (drawerMenuOption.name == 'drawerOption11'.tr) {
          drawerMenuOption.subMenu ??= _buildStoreSubMenu(roleType);
        }
        // Submenú de Becas: se construye desde subMenuListBecas
        if (drawerMenuOption.name == 'drawerOption12'.tr) {
          if (drawerMenuOption.subMenu == null) {
            List<DrawerMenuOption> tempSubMenuBecas = [];
            for (var e in AppConstants.subMenuListBecas) {
              // "Proceso de Solicitud" (subMenuDrawer26): solo si la campaña está abierta.
              if (e['name'] == 'subMenuDrawer26'.tr &&
                  !(appController?.showSubProcesoSolicitud ?? false)) {
                continue;
              }
              // "Resolución" (subMenuDrawer27): solo si la resolución está publicada
              // y este padre tiene resolución.
              if (e['name'] == 'subMenuDrawer27'.tr &&
                  !(appController?.showSubResolucion ?? false)) {
                continue;
              }
              // "Libros becados del curso" (subMenuDrawer29) y
              // "Libros concedidos al alumno" (subMenuDrawer28): solo si la resolución
              // está publicada y este padre tiene al menos un hijo CONCEDIDO.
              if ((e['name'] == 'subMenuDrawer28'.tr ||
                      e['name'] == 'subMenuDrawer29'.tr) &&
                  !(appController?.showSubLibros ?? false)) {
                continue;
              }
              tempSubMenuBecas.add(DrawerMenuOption.fromJson(e));
            }
            drawerMenuOption.subMenu = tempSubMenuBecas;
          }
        }
        // La pestaña Becas solo se añade si se cumplen los dos niveles de visibilidad
        if (drawerMenuOption.name == 'drawerOption12'.tr &&
            !(appController?.showBecasSection ?? false)) {
          continue;
        }
        // Servicios del Centro: submenú con Solicitudes, Servicios contratados y Recibos
        if (drawerMenuOption.name == 'drawerOption14'.tr) {
          drawerMenuOption.subMenu ??= [
            DrawerMenuOption(
              name: 'subMenuDrawer32'.tr,
            ),
            DrawerMenuOption(
              name: 'subMenuDrawer33'.tr,
            ),
            DrawerMenuOption(
              name: 'subMenuDrawer34'.tr,
            ),
          ];
        }
        // La pestaña Autorizaciones no tiene switch global: siempre visible para padres
        drawerMenuOptionList.add(drawerMenuOption);
      }
    }
    return drawerMenuOptionList;
  }

  /// Submenú de la Tienda (Mis Datos, Mis Compras, Tienda Online, Carrito, Cupones).
  List<DrawerMenuOption> _buildStoreSubMenu(RoleType? roleType) {
    List<DrawerMenuOption> tempSubMenu = [];
    for (var e in AppConstants.subMenuListStore) {
      DrawerMenuOption option = DrawerMenuOption.fromJson(e);
      if (option.name == "subMenuDrawer16".tr) {
        option.subMenu = buildSubMenu(
            classId: "",
            studentId: "",
            className: "",
            studentName: "",
            roleType: roleType,
            teacherDrawerMenuName: 'subMenuDrawer16'.tr);
      }
      tempSubMenu.add(option);
    }
    return tempSubMenu;
  }

  List<DrawerMenuOption> buildSubMenu(
      {required String classId,
      required String studentId,
      required String className,
      required String studentName,
      required RoleType? roleType,
      String? teacherDrawerMenuName,
      String? isShowAssistant}) {
    List<DrawerMenuOption> subMenu = [];
    if (isShowAssistant != null) {
      DrawerMenuOption drawerMenuOption = DrawerMenuOption.fromJson({
        "name": "menu1".tr,
      });
      subMenu.add(drawerMenuOption);

      DrawerMenuOption drawerMenuOption1 = DrawerMenuOption.fromJson({
        "name": "menu2".tr,
      });
      drawerMenuOption1.wpUserId = studentId;
      subMenu.add(drawerMenuOption1);
    } else if (roleType != null && roleType == RoleType.teacher) {
      if (teacherDrawerMenuName == 'drawerOption8'.tr) {
        for (var e in AppConstants.classSubMenuListTeacher) {
          DrawerMenuOption drawerMenuOption = DrawerMenuOption.fromJson(e);
          drawerMenuOption.classId = classId;
          drawerMenuOption.wpUserId = studentId;
          drawerMenuOption.className = className;
          drawerMenuOption.studentName = studentName;
          subMenu.add(drawerMenuOption);
        }
      } else if (teacherDrawerMenuName == 'drawerOption9'.tr) {
        for (var e in AppConstants.teachingSubMenuListTeacher) {
          DrawerMenuOption drawerMenuOption = DrawerMenuOption.fromJson(e);
          drawerMenuOption.classId = classId;
          drawerMenuOption.wpUserId = studentId;
          drawerMenuOption.className = className;
          drawerMenuOption.studentName = studentName;
          subMenu.add(drawerMenuOption);
        }
      } else if (teacherDrawerMenuName == 'drawerOption10'.tr) {
        for (var e in AppConstants.dinningSubMenuListTeacher) {
          DrawerMenuOption drawerMenuOption = DrawerMenuOption.fromJson(e);
          drawerMenuOption.classId = classId;
          drawerMenuOption.wpUserId = studentId;
          drawerMenuOption.className = className;
          drawerMenuOption.studentName = studentName;
          subMenu.add(drawerMenuOption);
        }
      } else if (teacherDrawerMenuName == 'Utilidades') {
        for (var e in AppConstants.utilitiesSubMenuListTeacher) {
          DrawerMenuOption drawerMenuOption = DrawerMenuOption.fromJson(e);
          subMenu.add(drawerMenuOption);
        }
      } else if (teacherDrawerMenuName == 'subMenuDrawer16'.tr) {
        for (var e in AppConstants.subMenuListProducts) {
          subMenu.add(DrawerMenuOption.fromJson(e));
        }
      }
    } else {
      if (teacherDrawerMenuName == 'drawerOption10'.tr) {
        for (var e in AppConstants.dinningSubMenuListTeacher) {
          if (e['name'] == 'subMenuDrawer11'.tr &&
              roleType == RoleType.student) {
            continue;
          } else {
            DrawerMenuOption drawerMenuOption = DrawerMenuOption.fromJson(e);
            drawerMenuOption.classId = classId;
            drawerMenuOption.wpUserId = studentId;
            drawerMenuOption.className = className;
            drawerMenuOption.studentName = studentName;
            subMenu.add(drawerMenuOption);
          }
        }
        if (roleType == RoleType.parent) {
          for (var e in AppConstants.dinningSubMenuListParent) {
            DrawerMenuOption drawerMenuOption = DrawerMenuOption.fromJson(e);
            drawerMenuOption.classId = classId;
            drawerMenuOption.wpUserId = studentId;
            drawerMenuOption.className = className;
            drawerMenuOption.studentName = studentName;
            subMenu.add(drawerMenuOption);
          }
        }
      } else if (roleType == RoleType.parent &&
          teacherDrawerMenuName == "subMenuDrawer16".tr) {
        for (var e in AppConstants.subMenuListProducts) {
          DrawerMenuOption drawerMenuOption = DrawerMenuOption.fromJson(e);
          drawerMenuOption.classId = classId;
          drawerMenuOption.wpUserId = studentId;
          drawerMenuOption.className = className;
          drawerMenuOption.studentName = studentName;
          subMenu.add(drawerMenuOption);
        }
      } else {
        List<Map<String, dynamic>> subMenuList = AppConstants.subMenuList;
        // Estado del switch global del módulo Actitudinal
        bool classroomEventsEnabled =
            studentParentTeacherController.isClassroomEventsEnabled;
        for (var e in subMenuList) {
          if (e['name'] == "Envíos del Profesor" &&
              roleType == RoleType.student) {
            continue;
          } else if (e['name'] == "subMenuDrawer25".tr &&
              !classroomEventsEnabled) {
            // "Actitud" oculto si el switch global está desactivado
            continue;
          } else if (e['name'] == "subMenuDrawer9".tr &&
              !studentParentTeacherController.hasTransport) {
            // "Transporte" oculto si el alumno no tiene el servicio
            continue;
          } else if (e['name'] == "subMenuDrawer35".tr &&
              !studentParentTeacherController.isEvaluationIniEnabled) {
            // "Evaluación Inicial" oculta si el switch del panel está desactivado
            continue;
          } else {
            DrawerMenuOption drawerMenuOption = DrawerMenuOption.fromJson(e);
            drawerMenuOption.classId = classId;
            drawerMenuOption.wpUserId = studentId;
            drawerMenuOption.className = className;
            drawerMenuOption.studentName = studentName;
            subMenu.add(drawerMenuOption);
          }
        }
      }
    }

    return subMenu;
  }

  Widget _buildListOfDrawerOption(DrawerMenuOption drawerMenuOption) {
    if (drawerMenuOption.subMenu == null) {
      return Consumer<StudentParentTeacherController>(builder:
                    (context, studentParentTeacherController,child) {
        return ListTile(
          visualDensity: const VisualDensity(vertical: -1),
          leading: drawerMenuOption.icon == null
              ? const SizedBox.shrink()
              : SvgPicture.asset(
                  drawerMenuOption.icon!,
                  colorFilter: const ColorFilter.mode(
                      AppColors.secondary, BlendMode.srcIn),
                  width: 25,
                  height: 25,
                ),
          onTap: () {
            onDrawerItemClick(
                drawerMenuOption: drawerMenuOption,
                roleType:
                    studentParentTeacherController.currentLoggedInUserRole);
          },
          title: Row(
            children: [
              Expanded(
                child: Text(
                  drawerMenuOption.name ?? "-",
                  style: AppTextStyle.getOutfit500(
                      textSize: 18, textColor: AppColors.secondary),
                ),
              ),
              if (drawerMenuOption.name == 'Autorizaciones' &&
                  studentParentTeacherController.currentLoggedInUserRole == RoleType.parent &&
                  studentParentTeacherController.autorizacionesPendientesCount > 0)
                Container(
                  constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Center(
                    child: Text(
                      '${studentParentTeacherController.autorizacionesPendientesCount}',
                      style: AppTextStyle.getOutfit700(
                          textSize: 11, textColor: AppColors.white),
                    ),
                  ),
                ),
              if (drawerMenuOption.name == 'Comunicaciones' &&
                  studentParentTeacherController.comunicacionesNoLeidasCount > 0)
                Container(
                  constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Center(
                    child: Text(
                      studentParentTeacherController.comunicacionesNoLeidasCount > 99
                          ? '99+'
                          : '${studentParentTeacherController.comunicacionesNoLeidasCount}',
                      style: AppTextStyle.getOutfit700(
                          textSize: 11, textColor: AppColors.white),
                    ),
                  ),
                ),
              if (drawerMenuOption.name == 'Tutorías' &&
                  studentParentTeacherController.tutoriasActivasCount > 0)
                Container(
                  constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Center(
                    child: Text(
                      '${studentParentTeacherController.tutoriasActivasCount}',
                      style: AppTextStyle.getOutfit700(
                          textSize: 11, textColor: AppColors.white),
                    ),
                  ),
                ),
            ],
          ),
        );
      });
    } else {
      return ExpansionTile(
        visualDensity: const VisualDensity(vertical: -1),
        leading: drawerMenuOption.icon == null
            ? const SizedBox.shrink()
            : SvgPicture.asset(
                drawerMenuOption.icon ?? "",
                width: 25,
                height: 25,
                colorFilter: const ColorFilter.mode(
                    AppColors.secondary, BlendMode.srcIn),
              ),
        collapsedIconColor: AppColors.secondary,
        iconColor: AppColors.secondary,
        title: Text(
          drawerMenuOption.name ?? "",
          style: AppTextStyle.getOutfit500(
              textSize: 18, textColor: AppColors.secondary),
        ),
        children:
            drawerMenuOption.subMenu?.map(_buildListOfDrawerOption).toList() ??
                [],
      );
    }
  }

  //on click of drawer menu option
  void onDrawerItemClick(
      {required DrawerMenuOption drawerMenuOption,
      required RoleType? roleType}) {
    switch (drawerMenuOption.name ?? "") {
      case "Escritorio":
        AppConstants.mainScreenKey.currentState?.closeDrawer();
        studentParentTeacherController.setCurrentBottomIndexSelected(index: 0);
        break;
      case "Padres":
        if (roleType == RoleType.teacher) {
          Get.to(() => TeacherParentListScreen());
        } else if (roleType == RoleType.student) {
          AppConstants.mainScreenKey.currentState?.closeDrawer();
          studentParentTeacherController.setCurrentBottomIndexSelected(
              index: 2);
        }
        break;
      case "Clase":
        break;
      case "Eventos":
        AppConstants.mainScreenKey.currentState?.closeDrawer();
        roleType == RoleType.student || roleType == RoleType.teacher
            ? studentParentTeacherController.setCurrentBottomIndexSelected(
                index: 4)
            : studentParentTeacherController.setCurrentBottomIndexSelected(
                index: 5);
        break;
      case "Circulares":
        AppConstants.mainScreenKey.currentState?.closeDrawer();
        studentParentTeacherController.setCurrentBottomIndexSelected(index: 1);
        break;
      case "Comunicaciones":
        AppConstants.mainScreenKey.currentState?.closeDrawer();
        if (roleType == RoleType.parent) {
          studentParentTeacherController.setCurrentBottomIndexSelected(
              index: 2);
        } else {
          studentParentTeacherController.setCurrentBottomIndexSelected(
              index: 1);
        }
        break;
      case "Envíos del Profesor":
        Get.to(() => ChildCommunicationListScreen(
            studentWpUserId: "${drawerMenuOption.wpUserId}"));
        break;
      case "Alumnos":
        Get.to(() => StudentListScreen(),
            arguments: roleType == RoleType.teacher
                ? {"role": RoleType.teacher}
                : {
                    "role": roleType,
                    "wpUserId": drawerMenuOption.wpUserId,
                    "classId": drawerMenuOption.classId,
                    "className": drawerMenuOption.className,
                    "studentName": drawerMenuOption.studentName
                  });
        break;
      case "Clases":
        // if(roleType == RoleType)
        break;
      case "Gestión docente":
        break;
      case "Comedor":
        break;
      case "Horario":
        Get.to(() => TimeTableScreen(), arguments: {
          "role": roleType,
          "wpUserId": drawerMenuOption.wpUserId,
          "classId": drawerMenuOption.classId,
          "className": drawerMenuOption.className,
          "studentName": drawerMenuOption.studentName
        });
        break;
      case "Horarios":
        Get.to(() => TimeTableScreen(), arguments: {"role": RoleType.teacher});
        break;
      case "Profesores":
        Get.to(() => TeacherListScreen(),
            arguments: roleType == RoleType.teacher
                ? {"role": RoleType.teacher}
                : {
                    "role": roleType,
                    "wpUserId": drawerMenuOption.wpUserId,
                    "classId": drawerMenuOption.classId,
                    "className": drawerMenuOption.className,
                    "studentName": drawerMenuOption.studentName
                  });
        break;
      case "Asignaturas":
        Get.to(() => SubjectListScreen(),
            arguments: roleType == RoleType.teacher
                ? {"role": RoleType.teacher}
                : {
                    "role": roleType,
                    "wpUserId": drawerMenuOption.wpUserId,
                    "classId": drawerMenuOption.classId,
                    "className": drawerMenuOption.className,
                    "studentName": drawerMenuOption.studentName
                  });
        break;
      case "Exámenes/Trabajos":
        if (roleType == RoleType.teacher) {
          Get.to(() => ExamListScreen(), arguments: {"role": RoleType.teacher});
        } else {
          Get.to(() => ExamListScreen(), arguments: {
            "role": roleType,
            "wpUserId": drawerMenuOption.wpUserId,
            "classId": drawerMenuOption.classId,
            "className": drawerMenuOption.className,
            "studentName": drawerMenuOption.studentName
          });
        }
        break;
      case "Notas":
        if (roleType == RoleType.teacher) {
          Get.to(() => TeacherAddEditMarksScreen());
        } else {
          Get.to(() => GradeScreen(
              drawerMenuOption.classId ?? "", drawerMenuOption.wpUserId ?? ""));
        }
        break;
      case "Actitud":
        Get.to(() => ClassroomEventsScreen(
              studentId: drawerMenuOption.wpUserId ?? "",
              studentName: drawerMenuOption.studentName ?? "",
            ));
        break;
      case "Evaluación Inicial":
        Get.to(() => EvaluationIniScreen(
            studentName: drawerMenuOption.studentName ?? "",
            wpId: drawerMenuOption.wpUserId ?? ""));
        break;
      case "Evaluaciones":
        Get.to(() => EvaluationScreen(
            studentName: drawerMenuOption.studentName ?? "",
            cid: drawerMenuOption.classId ?? "",
            wpId: drawerMenuOption.wpUserId ?? ""));
        break;
      case "Ausencias":
        break;
      case "Transporte":
        // if(roleType == RoleType.)
        Get.to(() => TransportationScreen());
        break;
      case "Menu":
      case "Menú":
        Get.to(() => MenuScreen());
        break;
      case "Gestionar Servicio":
        Get.to(() => ManageServiceScreen());
        break;
      case "Dieta blanda":
        Get.to(() => const DietaBlandaScreen());
        break;
      case "Mi Horario":
        Get.to(() => TeacherScheduleScreen());
        // Get.to(() => TimeTableScreen(),
        //     arguments: roleType == RoleType.teacher
        //         ? {"role": RoleType.teacher}
        //         : {
        //       "role": roleType,
        //       "wpUserId": drawerMenuOption.wpUserId,
        //       "classId": drawerMenuOption.classId,
        //       "className": drawerMenuOption.className,
        //       "studentName": drawerMenuOption.studentName
        //     });
        break;
      case "Seguimiento":
        AppConstants.mainScreenKey.currentState?.closeDrawer();
        Get.to(() => TeacherFollowedUpScreen());
        break;
      case "Boletines Evaluación":
        AppConstants.mainScreenKey.currentState?.closeDrawer();
        Get.to(() => TeacherEvaluationSelectorScreen());
        break;
      case "Mis Datos":
        Get.to(() => MyDataScreen());
        break;
      case "Mis Compras Atenea":
        Get.to(() => OrderHistoryListScreen());
        break;
      case "Libros":
        // String url = 'https://colegioatenea.es/tienda-de-libros-app/';
        // Get.to(() => WebViewScreen(loadURL: url, label: 'Libros',));
        Get.to(() => SubCategoryListScreen(categoryName: 'Libros'));
        break;
      case "Uniformes":
        Get.to(() => SubCategoryListScreen(categoryName: 'Uniformes'));
        break;
      case "Material":
        Get.to(() => SubCategoryListScreen(categoryName: 'Material'));
        // String url = 'https://colegioatenea.es/tienda-de-material-app/';
        // Get.to(() => WebViewScreen(loadURL: url, label: 'Material',));
        break;
      case "Cuadernos":
        // String url = 'https://colegioatenea.es/product-category/cuadernos/';
        // Get.to(() => WebViewScreen(loadURL: url, label: 'Cuadernos',));
        Get.to(() =>
            ProductListScreen(categoryId: '713', categoryName: 'Cuadernos'));
        break;
      case "Agenda":
        // String url = 'https://colegioatenea.es/product-category/agenda/';
        // Get.to(() => WebViewScreen(loadURL: url, label: 'Agenda',));
        Get.to(
            () => ProductListScreen(categoryId: '723', categoryName: 'Agenda'));
        break;
      case "Reservas":
        Get.to(() =>
            ProductListScreen(categoryId: '1308', categoryName: 'Reservas'));
        break; 
      case "Carrito":
        // String url = 'https://colegioatenea.es/carrito2/';
        // Get.to(() => WebViewScreen(loadURL: url, label: 'Carrito',));
        Get.to(() => CartPageScreen());
        break;
      case "Cupones":
        // String url = 'https://colegioatenea.es/mi-cuenta/wc-smart-coupons/';
        // Get.to(() => WebViewScreen(
        //       loadURL: url,
        //       label: 'Cupones',
        //     ));
        Get.to(() => CouponsScreen());
        break;

      //sub menu of petites parent menu options click
      case "Informes":
        Get.to(() => const ReportListScreen(showInParent: "1"));
        break;

      case "Enviar mensaje a la Asistente":
        Get.to(() =>
            SendMessageToAssistant(studentId: drawerMenuOption.wpUserId ?? ""));
        break;
      //sub menu de Becas
      case "Proceso de Solicitud":
        studentParentTeacherController.openUrl(
            url: 'https://colegioatenea.es/solicitud-de-becas/');
        break;
      case "Resolución":
        Get.to(() => BecaResolucionScreen());
        break;
      case "Libros concedidos al alumno":
        Get.to(() => LibrosConcedidosScreen());
        break;
      case "Libros becados del curso":
        Get.to(() => LibrosBecadosCursoScreen());
        break;
      case "Buscador de alumnos":
        Get.to(() => const TeacherStudentSearchScreen());
        break;
      case "Localizador de profesores":
        Get.to(() => const TeacherLocatorScreen());
        break;
      case "Autorizaciones":
        if (roleType == RoleType.teacher) {
          Get.to(() => const AutorizacionesTutorScreen());
        } else {
          Get.to(() => const AutorizacionesScreen());
        }
        break;
      case "Servicios Contratados":
        break;
      case "Solicitudes":
        Get.to(() => const SolicitudesScreen());
        break;
      case "Servicios contratados":
        Get.to(() => const ServiciosContratadosScreen());
        break;
      case "Recibos":
        Get.to(() => const RecibosScreen());
        break;
      case "Mi jornada de hoy":
        Get.to(() => const JornadaScreen());
        break;
      case "Histórico de jornada":
        Get.to(() => const JornadaHistorialScreen());
        break;
      case "Tutorías":
        if (roleType == RoleType.teacher) {
          Get.to(() => const TutoriasProfesorScreen())
              ?.then((_) => studentParentTeacherController.fetchTutoriasActivasCount());
        } else {
          Get.to(() => const TutoriasPadreScreen())
              ?.then((_) => studentParentTeacherController.fetchTutoriasActivasCount());
        }
        break;
      default:
        break;
    }
  }
}

class DrawerMenuOption {
  //studentData means when parent login in which parent get data of student.
  //userData is data when student login and data of that student.

  String? name;
  String? icon;
  List<DrawerMenuOption>? subMenu;
  String? wpUserId;
  String? classId;
  String? className;
  String? studentName;

  DrawerMenuOption(
      {required this.name,
      this.icon,
      this.subMenu,
      this.wpUserId,
      this.classId,
      this.className,
      this.studentName});

  DrawerMenuOption.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    icon = json['icon'];
    if (json['subMenu'] != null) {
      subMenu!.clear();
      json['subMenu'].forEach((v) {
        subMenu!.add(DrawerMenuOption.fromJson(v));
      });
    }
  }
}
