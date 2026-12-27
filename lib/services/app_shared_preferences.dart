import 'dart:convert';

import 'package:colegia_atenea/models/login_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/assistant/assistant_login_model.dart';

class AppSharedPreferences {
  static const String _userDataKey = "userdata";
  static const String _baseAuthToken = "basicAuthToken";
  static const String _loggedInUserRole = "loggedInUserRole";
  static const String _loggedInUserCredential = "loggedInUserCredential";
  static const String _keyData = "keyData";
  static const String _availableRoles = "availableRoles";
  static const String _activeUserCredential = "activeUserCredential";
  static const String _biometricEnabled = "biometricEnabled";
  static const String _storeSectionVisible = "storeSectionVisible";

  static SharedPreferences? sharedPreferences;

  static Future<void> initialization() async {
    sharedPreferences = await SharedPreferences.getInstance();
  }

  //save login credentials
  static Future<void> saveLoggedInCredential({required Map<String,dynamic> userCredential}) async {
    await sharedPreferences?.setString(_loggedInUserCredential, jsonEncode(userCredential));
  }

  //get saved logged in credentials
  static Map<String,dynamic>? getSavedLoggedInCredential(){
    String? savedLoggedInCredential = sharedPreferences?.getString(_loggedInUserCredential);
    return  savedLoggedInCredential != null ? jsonDecode(savedLoggedInCredential) : null;
  }


  // save userdata
  static Future<void> saveUserData({required Userdata? userdata,String? basicAuthToken,String? role}) async{
    await sharedPreferences?.setString(_userDataKey, jsonEncode(userdata));
    if(basicAuthToken != null){
      await sharedPreferences?.setString(_baseAuthToken, basicAuthToken);
    }
    if(role != null){
      await sharedPreferences?.setString(_loggedInUserRole, role);
    }
  }

  //get user data
  static Userdata? getUserData() {
    String? userData = sharedPreferences?.getString(_userDataKey);
   if(userData != null){
     Userdata userdata = Userdata.fromJson(jsonDecode(userData));
     return userdata;
   }
    return null;
  }

  //save basic authentication token
  static Future<void> saveBasicAuthToken({required String basicAuthToken}) async{
    await sharedPreferences?.setString(_baseAuthToken, basicAuthToken);
  }

  //get basic authentication token
  static String? getBasicAthToken(){
    return sharedPreferences?.getString(_baseAuthToken);
  }

  /// Cabeceras que identifican al usuario ante el servidor. Van siempre juntas:
  /// sin la cookie, WordPress rechaza la cabecera Authorization con un 401.
  /// Vacío si no hay sesión iniciada.
  static Map<String, String> getSessionHeaders() {
    final String token = getBasicAthToken() ?? "";
    final String? userData = sharedPreferences?.getString(_userDataKey);
    final dynamic data = userData != null ? jsonDecode(userData) : null;
    final String cookies = data is Map ? "${data['cookies'] ?? ''}" : "";
    if (token.isEmpty || cookies.isEmpty) return {};
    return {'Authorization': "Basic $token", 'Cookie': cookies};
  }

  //save assistant logged in data
  static Future<void> saveAssistantLoggedInData(
      {required Assistant assistant,required String basicAuthToken}) async {
    final dataToSave = assistant.userdata?.data;  
    await sharedPreferences?.setString(_userDataKey, jsonEncode(dataToSave));
    await sharedPreferences?.setString(_loggedInUserRole, "assistant");
    await sharedPreferences?.setString(_baseAuthToken, basicAuthToken);
  }

  //get assistant logged in data
  static AssistantData? getAssistantLoggedInData() {
    String? assistantData = sharedPreferences?.getString(_userDataKey);
    if (assistantData == null) return null;
    final data = AssistantData.fromJson(jsonDecode(assistantData));  
    return data;
  }

  //get user logged in role
  static String? getUserLoggedInRole(){
    String? role = sharedPreferences?.getString(_loggedInUserRole);
    return role;
  }

  //save key data
  static Future<void> saveKeyData({KeyData? keyData}) async{
    await sharedPreferences?.setString(_keyData, jsonEncode(keyData));
  }

  //get key data
  static KeyData? getKeyData() {
    String? keyData = sharedPreferences?.getString(_keyData);
    return keyData != null ? KeyData.fromJson(jsonDecode(keyData)) : null;
  }

  // save available roles for profile switching
  static Future<void> saveAvailableRoles({required List<String> roles}) async {
    await sharedPreferences?.setString(_availableRoles, jsonEncode(roles));
  }

  // get available roles
  static List<String> getAvailableRoles() {
    String? roles = sharedPreferences?.getString(_availableRoles);
    if (roles == null) return [];
    return List<String>.from(jsonDecode(roles));
  }

  // save active user credential (for profile switching)
  static Future<void> saveActiveUserCredential({required String userName, required String userPassword}) async {
    await sharedPreferences?.setString(_activeUserCredential, jsonEncode({'userName': userName, 'userPassword': userPassword}));
  }

  // get active user credential
  static Map<String, dynamic>? getActiveUserCredential() {
    String? data = sharedPreferences?.getString(_activeUserCredential);
    return data != null ? jsonDecode(data) : null;
  }

  // save biometric lock preference
  static Future<void> saveBiometricEnabled({required bool enabled}) async {
    await sharedPreferences?.setBool(_biometricEnabled, enabled);
  }

  // get biometric lock preference (false by default)
  static bool getBiometricEnabled() {
    return sharedPreferences?.getBool(_biometricEnabled) ?? false;
  }

  // save store section visibility (profesores y asistentas)
  static Future<void> saveStoreSectionVisible({required bool visible}) async {
    await sharedPreferences?.setBool(_storeSectionVisible, visible);
  }

  // get store section visibility (false by default)
  static bool getStoreSectionVisible() {
    return sharedPreferences?.getBool(_storeSectionVisible) ?? false;
  }

  //logged out user
  static Future<void> loggedOutUser() async{
    await sharedPreferences?.remove(_userDataKey);
    await sharedPreferences?.remove(_loggedInUserRole);
    await sharedPreferences?.remove(_baseAuthToken);
    await sharedPreferences?.remove(_keyData);
    await sharedPreferences?.remove(_availableRoles);
    await sharedPreferences?.remove(_activeUserCredential);
  }
}


