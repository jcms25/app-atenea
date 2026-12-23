class LoginModel {
  bool? status;
  String? message;
  String? basicAuthToken;
  KeyData? keyData;
  Userdata? userdata;


  LoginModel({this.status, this.message, this.basicAuthToken, this.keyData,this.userdata});

  LoginModel.fromJson(Map<String, dynamic> json) {
    keyData =
    json['static'] != null ? KeyData.fromJson(json['static']) : null;
    status = json['status'];
    message = json['Message'];
    basicAuthToken = json['basicAuthToken'];
    userdata = json['userdata'] != null
        ? Userdata.fromJson(json['userdata'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (keyData != null) {
      data['static'] = keyData!.toJson();
    }
    data['status'] = status;
    data['Message'] = message;
    data['basicAuthToken'] = basicAuthToken;

    if (userdata != null) {
      data['userdata'] = userdata!.toJson();
    }
    return data;
  }
}

class Userdata {
  String? sid;
  String? wpUsrId;
  String? sRollNo;
  String? sFname;
  String? sMname;
  String? sLname;
  String? sDob;
  String? sGender;
  String? sAddress;
  String? sCity;
  String? sZipcode;
  String? sCountry;
  String? sPhone;
  String? sBloodGroup;
  String? sDoj;
  String? classId;
  String? classDate;
  String? stuImage;
  String? stuEmail;
  List<ParentData>? parentData;
  String? parentWpUsrId;
  String? pFname;
  String? pMname;
  String? pLname;
  String? pGender;
  String? pEdu;
  String? pPhone;
  String? pProfession;
  String? pBloodGroup;
  String? sPaddress;
  String? sPCity;
  String? sPCountry;
  String? sPZipCode;
  String? parentImage;
  String? parentEmail;
  List<StudentData>? studentData;
  String? className;
  String? userRole;
  String? cookies;
  String? tid;
  String? firstName;
  String? middleName;
  String? lastName;
  String? zipcode;
  String? country;
  String? city;
  String? address;
  String? empCode;
  String? dob;
  String? doj;
  String? dol;
  String? phone;
  String? qualification;
  String? gender;
  String? bloodGroup;
  String? position;
  String? wHours;
  String? familyCareHour;
  String? teacherImage;
  String? teacherEmail;
  String? tiendaToken;
  List<String>? userRoles;
  String? nif;

  /// Id de WordPress con el que se identifica al usuario en la Tienda:
  /// el del padre si es padre y, si no (profesor), el suyo propio.
  String? get storeWpUserId =>
      (parentWpUsrId != null && parentWpUsrId!.isNotEmpty)
          ? parentWpUsrId
          : wpUsrId;

  Userdata(
      {this.sid,
        this.wpUsrId,
        this.sRollNo,
        this.sFname,
        this.sMname,
        this.sLname,
        this.sDob,
        this.sGender,
        this.sAddress,
        this.sCity,
        this.sZipcode,
        this.sCountry,
        this.sPhone,
        this.sBloodGroup,
        this.sDoj,
        this.classId,
        this.classDate,
        this.stuImage,
        this.stuEmail,
        this.parentData,
        this.parentWpUsrId,
        this.pFname,
        this.pMname,
        this.pLname,
        this.pGender,
        this.pEdu,
        this.pPhone,
        this.pProfession,
        this.pBloodGroup,
        this.sPaddress,
        this.sPCity,
        this.sPCountry,
        this.sPZipCode,
        this.parentImage,
        this.parentEmail,
        this.studentData,
        this.className,
        this.userRole,
        this.cookies,
        this.tid,
        this.firstName,
        this.middleName,
        this.lastName,
        this.zipcode,
        this.country,
        this.city,
        this.address,
        this.empCode,
        this.dob,
        this.doj,
        this.dol,
        this.phone,
        this.qualification,
        this.gender,
        this.bloodGroup,
        this.position,
        this.wHours,
        this.familyCareHour,
        this.teacherImage,
        this.teacherEmail,
        this.tiendaToken,
        this.userRoles,
        this.nif,
      });

  Userdata.fromJson(Map<String, dynamic> json) {
    sid = json['sid'];
    wpUsrId = json['wp_usr_id'];
    sRollNo = json['s_rollno'];
    sFname = json['s_fname'];
    sMname = json['s_mname'];
    sLname = json['s_lname'];
    sDob = json['s_dob'];
    sGender = json['s_gender'];
    sAddress = json['s_address'];
    sCity = json['s_city'];
    sZipcode = json['s_zipcode'];
    sCountry = json['s_country'];
    sPhone = json['s_phone'];
    sBloodGroup = json['s_bloodgrp'];
    sDoj = json['s_doj'];
    classId = json['class_id'];
    classDate = json['class_date'];
    stuImage = json['stu_image'];
    stuEmail = json['stu_email'];
    if (json['user_roles'] != null) {
      if (json['user_roles'] is List) {
        userRoles = List<String>.from(json['user_roles']);
      } else if (json['user_roles'] is Map) {
        userRoles = List<String>.from(json['user_roles'].values);
      }
    }
    if (json['parentData'] != null) {
      parentData = <ParentData>[];
      json['parentData'].forEach((v) {
        parentData!.add(ParentData.fromJson(v));
      });
    }
    parentWpUsrId = json['parent_wp_usr_id'];
    pFname = json['p_fname'];
    pMname = json['p_mname'];
    pLname = json['p_lname'];
    pGender = json['p_gender'];
    pEdu = json['p_edu'];
    pPhone = json['p_phone'];
    pProfession = json['p_profession'];
    pBloodGroup = json['p_bloodgrp'];
    sPaddress = json['s_paddress'];
    sPCity = json['s_pcity'];
    sPCountry = json['s_pcountry'];
    sPZipCode = json['s_pzipcode'];
    parentImage = json['parent_image'];
    parentEmail = json['parent_email'];
    if (json['studentData'] != null) {
      studentData = <StudentData>[];
      json['studentData'].forEach((v) {
        studentData!.add(StudentData.fromJson(v));
      });
    }
    className = json['class_name'];
    userRole = json['user_role'];
    cookies = json['cookies'];

    tid = json['tid'];
    firstName = json['first_name'];
    middleName = json['middle_name'];
    lastName = json['last_name'];
    zipcode = json['zipcode'];
    country = json['country'];
    city = json['city'];
    address = json['address'];
    empCode = json['empcode'];
    dob = json['dob'];
    doj = json['doj'];
    dol = json['dol'];
    phone = json['phone'];
    qualification = json['qualification'];
    gender = json['gender'];
    bloodGroup = json['bloodgrp'];
    position = json['position'];
    wHours = json['whours'];
    familyCareHour = json['family_care_hour'];
    teacherImage = json['teacher_image'];
    teacherEmail = json['teacher_email'];
    tiendaToken = json['tiendaToken'];
    nif = json['nif'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['sid'] = sid;
    data['wp_usr_id'] = wpUsrId;
    data['s_rollno'] = sRollNo;
    data['s_fname'] = sFname;
    data['s_mname'] = sMname;
    data['s_lname'] = sLname;
    data['s_dob'] = sDob;
    data['s_gender'] = sGender;
    data['s_address'] = sAddress;
    data['s_city'] = sCity;
    data['s_zipcode'] = sZipcode;
    data['s_country'] = sCountry;
    data['s_phone'] = sPhone;
    data['s_bloodgrp'] = sBloodGroup;
    data['s_doj'] = sDoj;
    data['class_id'] = classId;
    data['class_date'] = classDate;
    data['stu_image'] = stuImage;
    data['stu_email'] = stuEmail;
    if (parentData != null) {
      data['parentData'] = parentData!.map((v) => v.toJson()).toList();
    }
    data['parent_wp_usr_id'] = parentWpUsrId;
    data['p_fname'] = pFname;
    data['p_mname'] = pMname;
    data['p_lname'] = pLname;
    data['p_gender'] = pGender;
    data['p_edu'] = pEdu;
    data['p_phone'] = pPhone;
    data['p_profession'] = pProfession;
    data['p_bloodgrp'] = pBloodGroup;
    data['s_paddress'] = sPaddress;
    data['s_pcity'] = sPCity;
    data['s_pcountry'] = sPCountry;
    data['s_pzipcode'] = sPZipCode;
    data['parent_image'] = parentImage;
    data['parent_email'] = parentEmail;
    if (studentData != null) {
      data['studentData'] = studentData!.map((v) => v.toJson()).toList();
    }
    data['class_name'] = className;
    data['user_role'] = userRole;
    data['cookies'] = cookies;


    data['tid'] = tid;
    data['first_name'] = firstName;
    data['middle_name'] = middleName;
    data['last_name'] = lastName;
    data['zipcode'] = zipcode;
    data['country'] = country;
    data['city'] = city;
    data['address'] = address;
    data['empcode'] = empCode;
    data['dob'] = dob;
    data['doj'] = doj;
    data['dol'] = dol;
    data['phone'] = phone;
    data['qualification'] = qualification;
    data['gender'] = gender;
    data['bloodgrp'] = bloodGroup;
    data['position'] = position;
    data['whours'] = wHours;
    data['family_care_hour'] = familyCareHour;
    data['teacher_image'] = teacherImage;
    data['teacher_email'] = teacherEmail;
    data['tiendaToken'] = tiendaToken;
    data['nif'] = nif;
    data['user_roles'] = userRoles;
    return data;
  }
}

class ParentData {
  String? pid;
  String? stuWpUsrId;
  String? parentWpUsrId;
  String? pFname;
  String? pMname;
  String? pLname;
  String? pGender;
  String? pEdu;
  String? pPhone;
  String? pProfession;
  String? pBloodgrp;
  String? sPcity;
  String? sPcountry;
  String? sPzipcode;
  String? sPaddress;
  String? pUser;
  String? pPw;
  String? credential;
  String? parentImage;
  String? parentEmail;

  ParentData(
      {this.pid,
        this.stuWpUsrId,
        this.parentWpUsrId,
        this.pFname,
        this.pMname,
        this.pLname,
        this.pGender,
        this.pEdu,
        this.pPhone,
        this.pProfession,
        this.pBloodgrp,
        this.sPcity,
        this.sPcountry,
        this.sPzipcode,
        this.sPaddress,
        this.pUser,
        this.pPw,
        this.credential,
        this.parentImage,
        this.parentEmail});

  ParentData.fromJson(Map<String, dynamic> json) {
    pid = json['pid'];
    stuWpUsrId = json['stu_wp_usr_id'];
    parentWpUsrId = json['parent_wp_usr_id'];
    pFname = json['p_fname'];
    pMname = json['p_mname'];
    pLname = json['p_lname'];
    pGender = json['p_gender'];
    pEdu = json['p_edu'];
    pPhone = json['p_phone'];
    pProfession = json['p_profession'];
    pBloodgrp = json['p_bloodgrp'];
    sPcity = json['s_pcity'];
    sPcountry = json['s_pcountry'];
    sPzipcode = json['s_pzipcode'];
    sPaddress = json['s_paddress'];
    pUser = json['p_user'];
    pPw = json['p_pw'];
    credential = json['Credential'];
    parentImage = json['parent_image'];
    parentEmail = json['parent_email'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['pid'] = pid;
    data['stu_wp_usr_id'] = stuWpUsrId;
    data['parent_wp_usr_id'] = parentWpUsrId;
    data['p_fname'] = pFname;
    data['p_mname'] = pMname;
    data['p_lname'] = pLname;
    data['p_gender'] = pGender;
    data['p_edu'] = pEdu;
    data['p_phone'] = pPhone;
    data['p_profession'] = pProfession;
    data['p_bloodgrp'] = pBloodgrp;
    data['s_pcity'] = sPcity;
    data['s_pcountry'] = sPcountry;
    data['s_pzipcode'] = sPzipcode;
    data['s_paddress'] = sPaddress;
    data['p_user'] = pUser;
    data['p_pw'] = pPw;
    data['Credential'] = credential;
    data['parent_image'] = parentImage;
    data['parent_email'] = parentEmail;
    return data;
  }
}

class StudentData {
  String? wpUsrId;
  String? classId;
  String? sid;
  String? sRollno;
  String? sFname;
  String? sMname;
  String? sLname;
  String? sDob;
  String? sGender;
  String? sAddress;
  String? sCountry;
  String? sZipcode;
  String? sPhone;
  String? sBloodgrp;
  String? sDoj;
  String? classDate;
  String? sCity;
  String? className;
  String? showAssistant;
  String? stuEmail;
  String? stuImage;

  StudentData(
      {this.wpUsrId,
        this.classId,
        this.sid,
        this.sRollno,
        this.sFname,
        this.sMname,
        this.sLname,
        this.sDob,
        this.sGender,
        this.sAddress,
        this.sCountry,
        this.sZipcode,
        this.sPhone,
        this.sBloodgrp,
        this.sDoj,
        this.classDate,
        this.sCity,
        this.className,
        this.showAssistant,
        this.stuEmail,
        this.stuImage});

  StudentData.fromJson(Map<String, dynamic> json) {
    wpUsrId = json['wp_usr_id'];
    classId = json['class_id'];
    sid = json['sid'];
    sRollno = json['s_rollno'];
    sFname = json['s_fname'];
    sMname = json['s_mname'];
    sLname = json['s_lname'];
    sDob = json['s_dob'];
    sGender = json['s_gender'];
    sAddress = json['s_address'];
    sCountry = json['s_country'];
    sZipcode = json['s_zipcode'];
    sPhone = json['s_phone'];
    sBloodgrp = json['s_bloodgrp'];
    sDoj = json['s_doj'];
    classDate = json['class_date'];
    sCity = json['s_city'];
    className = json['class_name'];
    showAssistant = json['show_assistant'];
    stuEmail = json['stu_email'];
    stuImage = json['stu_image'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['wp_usr_id'] = wpUsrId;
    data['class_id'] = classId;
    data['sid'] = sid;
    data['s_rollno'] = sRollno;
    data['s_fname'] = sFname;
    data['s_mname'] = sMname;
    data['s_lname'] = sLname;
    data['s_dob'] = sDob;
    data['s_gender'] = sGender;
    data['s_address'] = sAddress;
    data['s_country'] = sCountry;
    data['s_zipcode'] = sZipcode;
    data['s_phone'] = sPhone;
    data['s_bloodgrp'] = sBloodgrp;
    data['s_doj'] = sDoj;
    data['class_date'] = classDate;
    data['s_city'] = sCity;
    data['class_name'] = className;
    data['show_assistant'] = showAssistant;
    data['stu_email'] = stuEmail;
    data['stu_image'] = stuImage;
    return data;
  }
}

class KeyData {
  SandboxProductionData? sandbox;
  SandboxProductionData? production;

  KeyData({this.sandbox, this.production});

  KeyData.fromJson(Map<String, dynamic> json) {
    sandbox =
    json['sandbox'] != null ? SandboxProductionData.fromJson(json['sandbox']) : null;
    production = json['production'] != null
        ? SandboxProductionData.fromJson(json['production'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (sandbox != null) {
      data['sandbox'] = sandbox!.toJson();
    }
    if (production != null) {
      data['production'] = production!.toJson();
    }
    return data;
  }
}

class SandboxProductionData {
  String? clientKey;
  String? secretKey;
  String? redsysSecretKey;

  SandboxProductionData({this.clientKey, this.secretKey, this.redsysSecretKey});

  SandboxProductionData.fromJson(Map<String, dynamic> json) {
    clientKey = json['client_key'];
    secretKey = json['secret_key'];
    redsysSecretKey = json['redsys_secret_key'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['client_key'] = clientKey;
    data['secret_key'] = secretKey;
    data['redsys_secret_key'] = redsysSecretKey;
    return data;
  }
}
