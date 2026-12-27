import 'dart:convert';

import 'package:http/http.dart';

import 'app_shared_preferences.dart';

enum RequestType { post, get , delete}

class Api {

  static const String _baseURL = "https://colegioatenea.es/wp-json/scl-api/v1";

  // static const String _baseURL = "http://192.168.1.22/colegiaLive/wp-json/scl-api/v1";
  static String get localBaseURL => _baseURL;

  static const String _loginEndpoint = "login";
  static String get loginEndPoint => _loginEndpoint;

  static const String _logoutEndpoint = "logout";
  static String get logoutEndPoint => _logoutEndpoint;

  static const String _dashboardEndpoint = "dashboard/";
  static String get dashboardEndpoint => _dashboardEndpoint;

  static const String _childCommunicationEndpoint = "studentmessages";
  static String get childCommunicationEndpoint => _childCommunicationEndpoint;

  static const String _transportEndpoint = "transports";
  static String get transportEndpoint => _transportEndpoint;

  static const String _timeTableEndpoint = "timetable";
  static String get timeTableEndpoint => _timeTableEndpoint;

  static const String _teacherEndpoint = "teachers";
  static String get teacherEndpoint => _teacherEndpoint;

  static const String  _teacherDetailsEndPoint = "teacher";
  static String get teacherDetailsEndPoint => _teacherDetailsEndPoint;

  static const String _studentEndpoint = "students";
  static String get studentEndpoint => _studentEndpoint;

  static const String _studentDetailsEndpoint = "student";
  static String get studentDetailsEndpoint => _studentDetailsEndpoint;


  static const String _teacherListForMessageSend = "teacherList";
  static String get teacherListForMessageSend => _teacherListForMessageSend;

  static const String _subjectEndpoint = "subjects";
  static String get subjectEndpoint => _subjectEndpoint;

  static const String _subjectDetailEndpoint = "subject";
  static String get subjectDetailEndpoint => _subjectDetailEndpoint;

  static const String _listOfAllMessages = "parentSendMessage";
  static String get listOfAllMessages => _listOfAllMessages;

  // Modelo chat unificado (conversación = pareja de usuarios / grupo difusor)
  static const String _chatList = "chat-list";
  static String get chatList => _chatList;

  static const String _chatDetail = "chat-detail";
  static String get chatDetail => _chatDetail;

  static const String _markChatRead = "mark-chat-read";
  static String get markChatRead => _markChatRead;

  static const String _clearChat = "clear-chat";
  static String get clearChat => _clearChat;

  static const String _updateDeviceToken = "update-device-token";
  static String get updateDeviceToken => _updateDeviceToken;

  static const String _studentsWithParents = "teacher/students-with-parents";
  static String get studentsWithParents => _studentsWithParents;

  static const String _getUserRoles = "get-user-roles";
  static String get getUserRoles => _getUserRoles;

  static const String _eventListEndpoint = "events";
  static String get eventListEndPoint => _eventListEndpoint;

  static const String _studentParentExamListPoint = "exams";
  static String get studentParentExamListPoint => _studentParentExamListPoint;

  static const String _examDetailEndPoint = "exam";
  static String get examDetailEndPoint => _examDetailEndPoint;

  static const String _evaluationEndPoint = "evaluation";
  static String get evaluationEndPoint => _evaluationEndPoint;

  static const String _evaluationPDFDownloadEndpoint = "evaluationpdf";
  static String get evaluationPDFDownloadEndpoint => _evaluationPDFDownloadEndpoint;

  //evaluación inicial (padres y alumnos)
  static const String _evaluationIniEnabledEndPoint = "evaluation-ini/enabled";
  static String get evaluationIniEnabledEndPoint => _evaluationIniEnabledEndPoint;

  static const String _evaluationIniEndPoint = "evaluation-ini";
  static String get evaluationIniEndPoint => _evaluationIniEndPoint;

  //tienda: categorías ocultas en woo-close (menú lateral)
  static const String _tiendaHiddenCategoriesEndPoint = "tienda/categorias-ocultas";
  static String get tiendaHiddenCategoriesEndPoint => _tiendaHiddenCategoriesEndPoint;


  static const String _updateStudentProfile = "update_student_profile";
  static String get updateStudentProfile => _updateStudentProfile;

  static const String _updateParentProfile = "update_parent_profile";
  static String get updateParentProfile => _updateParentProfile;

  static const String _updateTeacherProfile = "update_teacher_profile";
  static String get updateTeacherProfile => _updateTeacherProfile;

  //Teacher side end points
  // static const String _teacherEventsList = "teacher/events";
  // static String get teacherEventsList => _teacherEndpoint;

 static const String _teacherClassList = "teacher/classlist";
 static String get teacherClassList => _teacherClassList;

  static const String _assistantClassList = "classlist";
  static String get assistantClassList => _assistantClassList;

 static const String _teacherSubjectList = "teacher/subjectlist";
 static String get teacherSubjectList => _teacherSubjectList;

 static const String _teacherStudentList = "teacher/studentlist";
 static String get teacherStudentList => _teacherStudentList;

 static const String _teacherEventList = "teacher/events";
 static String get teacherEventList => _teacherEventList;

 static const String _teacherSideListOfProfessor = "teacher/teacherlist";
 static String get teacherSideListOfProfessor => _teacherSideListOfProfessor;

  static const String _teacherSideListOfParents = "teacher/parentist";
  static String get teacherSideListOfParents => _teacherSideListOfParents;

  static const String _teacherFollowedUp = "teacher/followup";
  static String get teacherFollowedUp => _teacherFollowedUp;

  static const String _teacherExamListPoint = "teacher/exams";
  static String get teacherExamListPoint => _teacherExamListPoint;

  static const String _teacherAddExamEndPoint = "exams";
  static String get teacherAddExamEndPoint => _teacherAddExamEndPoint;

  static const String _teacherEditExamEndPoint = "exam";
  static String get teacherEditExam => _teacherEditExamEndPoint;

  static const String _teacherMarksListEndPoint = "teacher/markslist";
  static String get teacherMarksListEndPoint => _teacherMarksListEndPoint;

  static const String _teacherMarksAddEditListEndPoint = "marks";
  static String get teacherMarksAddEditList => _teacherMarksAddEditListEndPoint;

  static const String _teacherMyScheduleEndPoint = "teacher/timetable";
  static String get teacherMyScheduleEndPoint => _teacherMyScheduleEndPoint;

  static const String _teacherDeleteExam = "exam";
  static String get teacherDeleteExam => _teacherDeleteExam;


  //store api :
  static const String _billingDetailEndPoint = "tiendaprofile";
  static String get billingDetailEndPoint => _billingDetailEndPoint;

  static const String _billingEditDetailEndPoint =   "tiendaeditprofile";
  static String get billingEditDetailEndPoint => _billingEditDetailEndPoint;

  static const String _orderListEndPoint = "tiendauserorders?user_id";
  static String get orderListEndPoint => _orderListEndPoint;

  static const String _orderDetailEndPoint = "tiendaUserorderdetails?order_id";
  static String get orderDetailEndPoint => _orderDetailEndPoint;

  
  //Dinning Section
  static const String _dinningSectionEndPoint = "diningmenu";
  static String get dinningSectionEndPoint => _dinningSectionEndPoint;
  static const String _dinningMonthEndPoint = "diningmenu/month";
  static String get dinningMonthEndPoint => _dinningMonthEndPoint;

  static const String _dinningStudentListEndPoint = "diningstudents";
  static String get dinningStudentListEndPoint => _dinningStudentListEndPoint;

  static const String _addEditDinningTeacherSide = "diningservice";
  static String get addEditDinningTeacherSide => _addEditDinningTeacherSide;

  static const String _dinningDaysList = "schoolcalendardays";
  static String get dinningDaysList => _dinningDaysList;

  // ============================================================
  // MÓDULO ACTITUDINAL
  // ============================================================
  static const String _classroomEventsEnabledEndPoint = "classroom-events/enabled";
  static String get classroomEventsEnabledEndPoint => _classroomEventsEnabledEndPoint;

  static const String _classroomTagsEndPoint = "classroom-tags";
  static String get classroomTagsEndPoint => _classroomTagsEndPoint;

  static const String _classroomEventsEndPoint = "classroom-events";
  static String get classroomEventsEndPoint => _classroomEventsEndPoint;

  static const String _classroomSubjectByDatetimeEndPoint =
      "classroom-event/subject-by-datetime";
  static String get classroomSubjectByDatetimeEndPoint =>
      _classroomSubjectByDatetimeEndPoint;

  static const String _classroomEventSaveEndPoint = "classroom-event";
  static String get classroomEventSaveEndPoint => _classroomEventSaveEndPoint;

  static const String _classroomEventsBulkEndPoint = "classroom-events-bulk";
  static String get classroomEventsBulkEndPoint =>
      _classroomEventsBulkEndPoint;

  // ============================================================
  // MÓDULO BECAS
  // ============================================================
  // Switch "Abrir solicitud" — campaña de becas activa
    static const String _becasCampaignOpenEndPoint = "becas/campaign/open";
    static String get becasCampaignOpenEndPoint => _becasCampaignOpenEndPoint;

    // Switch "Publicar resolución" — resolución de becas publicada
    static const String _becasVisibleEndPoint = "becas/visible";
    static String get becasVisibleEndPoint => _becasVisibleEndPoint;

    // Resolución de beca por hijo. Se le concatena "/{parent_user_id}"
    static const String _becaResolucionEndPoint = "beca/resolucion";
    static String get becaResolucionEndPoint => _becaResolucionEndPoint;

    // Libros concedidos a un alumno. Se le concatena "/{student_id}"
    static const String _becaLibrosAlumnoEndPoint = "beca/libros-alumno";
    static String get becaLibrosAlumnoEndPoint => _becaLibrosAlumnoEndPoint;

    // Libros becados del curso de un alumno. Se le concatena "/{student_id}"
    static const String _becaLibrosCursoEndPoint = "beca/libros-curso";
    static String get becaLibrosCursoEndPoint => _becaLibrosCursoEndPoint;

    // ============================================================
    // MÓDULO AUTORIZACIONES
    // ============================================================
    static const String _autorizacionesPendientesEndPoint = "autorizaciones/pendientes";
    static String get autorizacionesPendientesEndPoint => _autorizacionesPendientesEndPoint;

    static const String _autorizacionesFirmarEndPoint = "autorizaciones/firmar";
    static String get autorizacionesFirmarEndPoint => _autorizacionesFirmarEndPoint;

    static const String _autorizacionesSegundaFirmaEndPoint = "autorizaciones/segunda-firma";
    static String get autorizacionesSegundaFirmaEndPoint => _autorizacionesSegundaFirmaEndPoint;

    static const String _autorizacionesHistorialEndPoint = "autorizaciones/historial";
    static String get autorizacionesHistorialEndPoint => _autorizacionesHistorialEndPoint;

    static const String _autorizacionesTutorClaseEndPoint = "autorizaciones/tutor/clase";
    static String get autorizacionesTutorClaseEndPoint => _autorizacionesTutorClaseEndPoint;

    static const String _autorizacionesTutorPlantillasEndPoint = "autorizaciones/tutor/plantillas";
    static String get autorizacionesTutorPlantillasEndPoint => _autorizacionesTutorPlantillasEndPoint;

    static const String _autorizacionesTutorEnviarEndPoint = "autorizaciones/tutor/enviar";
    static String get autorizacionesTutorEnviarEndPoint => _autorizacionesTutorEnviarEndPoint;

    static const String _autorizacionesTutorRegistroEndPoint = "autorizaciones/tutor/registro";
    static String get autorizacionesTutorRegistroEndPoint => _autorizacionesTutorRegistroEndPoint;

    static const String _autorizacionesAmbitosEndPoint = "autorizaciones/ambitos";
    static String get autorizacionesAmbitosEndPoint => _autorizacionesAmbitosEndPoint;

    // MÓDULO TUTORÍAS
    static const String _tutoriasHistorialEndPoint = "tutorias/historial";
    static String get tutoriasHistorialEndPoint => _tutoriasHistorialEndPoint;

    static const String _tutoriasAceptarEndPoint = "tutorias/aceptar";
    static String get tutoriasAceptarEndPoint => _tutoriasAceptarEndPoint;

    static const String _tutoriasCancelarEndPoint = "tutorias/cancelar";
    static String get tutoriasCancelarEndPoint => _tutoriasCancelarEndPoint;

    static const String _tutoriasPadreProfesoresEndPoint = "tutorias/padre/profesores";
    static String get tutoriasPadreProfesoresEndPoint => _tutoriasPadreProfesoresEndPoint;

    static const String _tutoriasPadreActivasEndPoint = "tutorias/padre/activas";
    static String get tutoriasPadreActivasEndPoint => _tutoriasPadreActivasEndPoint;

    static const String _tutoriasPadreHistoricoEndPoint = "tutorias/padre/historico";
    static String get tutoriasPadreHistoricoEndPoint => _tutoriasPadreHistoricoEndPoint;

    static const String _tutoriasPadreSolicitarEndPoint = "tutorias/padre/solicitar";
    static String get tutoriasPadreSolicitarEndPoint => _tutoriasPadreSolicitarEndPoint;

    static const String _tutoriasPadreProponerEndPoint = "tutorias/padre/proponer";
    static String get tutoriasPadreProponerEndPoint => _tutoriasPadreProponerEndPoint;

    static const String _tutoriasProfesorAlumnosEndPoint = "tutorias/profesor/alumnos";
    static String get tutoriasProfesorAlumnosEndPoint => _tutoriasProfesorAlumnosEndPoint;

    static const String _tutoriasProfesorSolicitarEndPoint = "tutorias/profesor/solicitar";
    static String get tutoriasProfesorSolicitarEndPoint => _tutoriasProfesorSolicitarEndPoint;

    static const String _tutoriasProfesorPendientesEndPoint = "tutorias/profesor/pendientes";
    static String get tutoriasProfesorPendientesEndPoint => _tutoriasProfesorPendientesEndPoint;

    static const String _tutoriasProfesorAgendaEndPoint = "tutorias/profesor/agenda";
    static String get tutoriasProfesorAgendaEndPoint => _tutoriasProfesorAgendaEndPoint;

    static const String _tutoriasProfesorActaPendientesEndPoint = "tutorias/profesor/acta-pendientes";
    static String get tutoriasProfesorActaPendientesEndPoint => _tutoriasProfesorActaPendientesEndPoint;

    static const String _tutoriasProfesorAplazarEndPoint = "tutorias/profesor/aplazar";
    static String get tutoriasProfesorAplazarEndPoint => _tutoriasProfesorAplazarEndPoint;

    static const String _tutoriasProfesorNuevaPropuestaEndPoint = "tutorias/profesor/nueva-propuesta";
    static String get tutoriasProfesorNuevaPropuestaEndPoint => _tutoriasProfesorNuevaPropuestaEndPoint;

    static const String _tutoriasProfesorHistoricoEndPoint = "tutorias/profesor/historico";
    static String get tutoriasProfesorHistoricoEndPoint => _tutoriasProfesorHistoricoEndPoint;    

    static const String _tutoriasAsistentesSelectorEndPoint = "tutorias/asistentes-selector";
    static String get tutoriasAsistentesSelectorEndPoint => _tutoriasAsistentesSelectorEndPoint;

    static const String _tutoriasEnviarAFirmarEndPoint = "tutorias/enviar-a-firmar";
    static String get tutoriasEnviarAFirmarEndPoint => _tutoriasEnviarAFirmarEndPoint;

    static const String _tutoriasFirmaPendientesEndPoint = "tutorias/firma-pendientes";
    static String get tutoriasFirmaPendientesEndPoint => _tutoriasFirmaPendientesEndPoint;

    static const String _tutoriasFirmarEndPoint = "tutorias/firmar";
    static String get tutoriasFirmarEndPoint => _tutoriasFirmarEndPoint;

    static const String _tutoriasEstadoFirmasEndPoint = "tutorias/estado-firmas";
    static String get tutoriasEstadoFirmasEndPoint => _tutoriasEstadoFirmasEndPoint;

    static const String _tutoriasFinalizarActaEndPoint = "tutorias/finalizar-acta";
    static String get tutoriasFinalizarActaEndPoint => _tutoriasFinalizarActaEndPoint;

    static const String _tutoriasProfesorEnProcesoFirmaEndPoint = "tutorias/profesor/en-proceso-firma";
    static String get tutoriasProfesorEnProcesoFirmaEndPoint => _tutoriasProfesorEnProcesoFirmaEndPoint;

    static const String _tutoriasActaPdfEndPoint = "tutorias/acta-pdf";
    static String get tutoriasActaPdfEndPoint => _tutoriasActaPdfEndPoint;

    static const String _tutoriasCountActivasEndPoint = "tutorias/count-activas";
    static String get tutoriasCountActivasEndPoint => _tutoriasCountActivasEndPoint;

    // ============================================================
    // MÓDULO SERVICIOS CONTRATADOS
    // ============================================================
    static const String _serviciosContratadosMisServiciosEndPoint = "servicios-contratados/mis-servicios";
    static String get serviciosContratadosMisServiciosEndPoint => _serviciosContratadosMisServiciosEndPoint;
    static const String _serviciosContratadosMisRecibosEndPoint = "servicios-contratados/mis-recibos";
    static String get serviciosContratadosMisRecibosEndPoint => _serviciosContratadosMisRecibosEndPoint;

    // ============================================================
    // MÓDULO SOLICITUDES
    // ============================================================
    static const String _solicitudesFormulariosEndPoint = "solicitudes/formularios";
    static String get solicitudesFormulariosEndPoint => _solicitudesFormulariosEndPoint;
    static const String _solicitudesMisHijosEndPoint = "solicitudes/mis-hijos";
    static String get solicitudesMisHijosEndPoint => _solicitudesMisHijosEndPoint;
    static const String _solicitudesEnviarEndPoint = "solicitudes/enviar";
    static String get solicitudesEnviarEndPoint => _solicitudesEnviarEndPoint;
    static const String _solicitudesMisSolicitudesEndPoint = "solicitudes/mis-solicitudes";
    static String get solicitudesMisSolicitudesEndPoint => _solicitudesMisSolicitudesEndPoint;

    /// Rutas anteriores al inicio de sesión: no llevan credenciales.
    static const Set<String> _publicEndPoints = {_loginEndpoint, _getUserRoles};

    static Future<Map<String, dynamic>> httpRequest(
      {required RequestType requestType,
      required String endPoint,
      Map<String, String>? header,
      Map<String, dynamic>? body}) async {

    try {
      final Map<String, String> headers = {
        if (!_publicEndPoints.contains(endPoint))
          ...AppSharedPreferences.getSessionHeaders(),
        ...?header,
      };
      Response response;
      if (requestType == RequestType.get) {
        response = await get(Uri.parse("$_baseURL/$endPoint"), headers: headers,);
      } else if (requestType == RequestType.delete){
        response = await delete(Uri.parse("$_baseURL/$endPoint"),headers: headers);
      }
      else {
        response = await post(Uri.parse("$_baseURL/$endPoint"),
            headers: headers, body: body);
      }
      if (response.statusCode == 200) {
        dynamic res = jsonDecode(response.body);
        return res;
      }
      else if (response.statusCode == 401) {
        return {"status": false, "unauthorized": true, "message": "No autorizado"};
      }
        else {
        return {"status": false, "message": "Por favor, inténtalo de nuevo"};
      }

    } catch (exception) {
      return {"status": false, "message": '$exception'};
    }

  }
}
