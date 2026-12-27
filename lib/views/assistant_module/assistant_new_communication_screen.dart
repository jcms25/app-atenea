import 'package:auto_size_text/auto_size_text.dart';
import 'package:colegia_atenea/models/assistant/assistant_login_model.dart';
import 'package:colegia_atenea/models/assistant/assistant_sub_slot_model.dart';
import 'package:colegia_atenea/services/app_shared_preferences.dart';
import 'package:colegia_atenea/utils/app_colors.dart';
import 'package:colegia_atenea/utils/text_style.dart';
import 'package:colegia_atenea/views/custom_widgets/custom_loader.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

import '../../models/assistant/parent_model_assistant_model.dart';
import '../../services/api_class.dart';

enum SelectOptionFromCategory1 { todo, bastante, poco, nada }

enum SelectOptionFromCategory2 { si, no }

enum SelectOptionFromCategory3 { pipi, caca }

class NewCommunication extends StatefulWidget {
  final String? classId;
  final String? studentId;
  final List<TempParentModel>? listOfParent;

  const NewCommunication(
      {super.key,
      this.classId,
      this.studentId,
      this.listOfParent});

  @override
  State<StatefulWidget> createState() {
    return NewCommunicationChild();
  }
}

class NewCommunicationChild extends State<NewCommunication> {
  final TextEditingController _subject = TextEditingController();
  final TextEditingController _message = TextEditingController();
  List<TextEditingController>? _controllers = [];

  String fileName = "asChoose".tr;
  int isFileSelected = 0; //0 file not selected , 1 file selected

  //subSlot list.
  List<SubSlotData> subSlotData = [];

  //this will store values of switch which is assign to each slot.
  List<bool> _slotValue = [];

  //selected values for desayuno
  SelectOptionFromCategory1? desayunoCategorySelected;

  void setDesayunoCategorySelected(
      SelectOptionFromCategory1? selectCategory) async {
    setState(() {
      desayunoCategorySelected = selectCategory;
    });
  }

  //selected values for merienda
  SelectOptionFromCategory1? meriendaOptions;

  void setMeriendaOptionSelected(
      SelectOptionFromCategory1? selectCategory) async {
    setState(() {
      meriendaOptions = selectCategory;
    });
  }

  //selected values for comida
  SelectOptionFromCategory1? comidaOptions;

  void setComidaOptionSelected(
      SelectOptionFromCategory1? selectCategory) async {
    setState(() {
      comidaOptions = selectCategory;
    });
  }

  //selected value for sueno
  SelectOptionFromCategory2? suenoOptions;

  void setSuenoOptionSelected(SelectOptionFromCategory2? selectCategory) async {
    setState(() {
      suenoOptions = selectCategory;
    });
  }

  //selected values for Aseo
  List<SelectOptionFromCategory3> selectedAseoOptions = [];

  void addSelectedAseoOption(SelectOptionFromCategory3 selectedOption) async {
    setState(() {
      selectedAseoOptions.add(selectedOption);
    });
  }

  void removeSelectedAseoOption(
      SelectOptionFromCategory3 selectedOption) async {
    setState(() {
      selectedAseoOptions.remove(selectedOption);
    });
  }

  bool value = false;
  bool isLoading = false;
  TextStyle labelTextStyle = const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w400,
      fontFamily: "Outfit",
      color: AppColors.secondary);

  @override
  void initState() {
    super.initState();
    isLoading = true;
    getSubSlotList();
  }

  @override
  void dispose() {
    super.dispose();
    for (TextEditingController e in _controllers!) {
      e.dispose();
    }
    _slotValue.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'asNew2'.tr,
          style: const TextStyle(
              fontFamily: "Outfit",
              fontWeight: FontWeight.w500,
              fontSize: 20,
              color: AppColors.white),
        ),
      ),
      body: ScrollConfiguration(
        behavior: const ScrollBehavior().copyWith(overscroll: false),
        child: SingleChildScrollView(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "asSub".tr,
                      style: labelTextStyle,
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width,
                      height: 60,
                      padding: const EdgeInsets.symmetric(
                          vertical: 5, horizontal: 10),
                      decoration: BoxDecoration(
                          // color: AppColors.primary.withOpacity(0.05),
                          color: AppColors.primary.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(5)),
                      child: TextField(
                        controller: _subject,
                        decoration:
                            const InputDecoration(border: InputBorder.none),
                        cursorColor: AppColors.primary,
                        cursorHeight: 10,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Text(
                      "asMsg".tr,
                      style: labelTextStyle,
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width,
                      height: 60,
                      padding: const EdgeInsets.symmetric(
                          vertical: 5, horizontal: 10),
                      decoration: BoxDecoration(
                          // color: AppColors.primary.withOpacity(0.05),
                          color: AppColors.primary.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(5)),
                      child: TextField(
                        controller: _message,
                        decoration:
                            const InputDecoration(border: InputBorder.none),
                        cursorColor: AppColors.primary,
                        cursorHeight: 10,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),

                    //New Data Added On 19-06-2024
                    Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [

                            //Desayuno
                            Text(
                              "Desayuno",
                              style: labelTextStyle.copyWith(
                                  fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  CustomCheckBoxTile(
                                      checkBoxStatus:
                                          desayunoCategorySelected ==
                                              SelectOptionFromCategory1.todo,
                                      checkBoxTileName: "Todo",
                                      onCheckboxClick: (value) {
                                        if (value != null && value != false) {
                                          setDesayunoCategorySelected(
                                              SelectOptionFromCategory1.todo);
                                        } else {
                                          setDesayunoCategorySelected(null);
                                        }
                                      }),
                                  CustomCheckBoxTile(
                                      checkBoxStatus:
                                          desayunoCategorySelected ==
                                              SelectOptionFromCategory1
                                                  .bastante,
                                      checkBoxTileName: "Bastante",
                                      onCheckboxClick: (value) {
                                        if (value != null && value != false) {
                                          setDesayunoCategorySelected(
                                              SelectOptionFromCategory1
                                                  .bastante);
                                        } else {
                                          setDesayunoCategorySelected(null);
                                        }
                                      }),
                                  CustomCheckBoxTile(
                                      checkBoxStatus:
                                          desayunoCategorySelected ==
                                              SelectOptionFromCategory1.poco,
                                      checkBoxTileName: "Poco",
                                      onCheckboxClick: (value) {
                                        if (value != null && value != false) {
                                          setDesayunoCategorySelected(
                                              SelectOptionFromCategory1.poco);
                                        } else {
                                          setDesayunoCategorySelected(null);
                                        }
                                      }),
                                  CustomCheckBoxTile(
                                      checkBoxStatus:
                                          desayunoCategorySelected ==
                                              SelectOptionFromCategory1.nada,
                                      checkBoxTileName: "Nada",
                                      onCheckboxClick: (value) {
                                        if (value != null && value != false) {
                                          setDesayunoCategorySelected(
                                              SelectOptionFromCategory1.nada);
                                        } else {
                                          setDesayunoCategorySelected(null);
                                        }
                                      }),
                                ],
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),

                            //Merienda
                            Text(
                              "Merienda",
                              style: labelTextStyle.copyWith(
                                  fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                CustomCheckBoxTile(
                                    checkBoxStatus: meriendaOptions ==
                                        SelectOptionFromCategory1.todo,
                                    checkBoxTileName: "Todo",
                                    onCheckboxClick: (value) {
                                      if (value != null && value != false) {
                                        setMeriendaOptionSelected(
                                            SelectOptionFromCategory1.todo);
                                      } else {
                                        setMeriendaOptionSelected(null);
                                      }
                                    }),
                                CustomCheckBoxTile(
                                    checkBoxStatus: meriendaOptions ==
                                        SelectOptionFromCategory1.bastante,
                                    checkBoxTileName: "Bastante",
                                    onCheckboxClick: (value) {
                                      if (value != null && value != false) {
                                        setMeriendaOptionSelected(
                                            SelectOptionFromCategory1.bastante);
                                      } else {
                                        setMeriendaOptionSelected(null);
                                      }
                                    }),
                                CustomCheckBoxTile(
                                    checkBoxStatus: meriendaOptions ==
                                        SelectOptionFromCategory1.poco,
                                    checkBoxTileName: "Poco",
                                    onCheckboxClick: (value) {
                                      if (value != null && value != false) {
                                        setMeriendaOptionSelected(
                                            SelectOptionFromCategory1.poco);
                                      } else {
                                        setMeriendaOptionSelected(null);
                                      }
                                    }),
                                CustomCheckBoxTile(
                                    checkBoxStatus: meriendaOptions ==
                                        SelectOptionFromCategory1.nada,
                                    checkBoxTileName: "Nada",
                                    onCheckboxClick: (value) {
                                      if (value != null && value != false) {
                                        setMeriendaOptionSelected(
                                            SelectOptionFromCategory1.nada);
                                      } else {
                                        setMeriendaOptionSelected(null);
                                      }
                                    }),
                              ],
                            ),
                            const SizedBox(
                              height: 10,
                            ),

                            //Comida
                            Text(
                              "Comida",
                              style: labelTextStyle.copyWith(
                                  fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 5,),
                            Row(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                CustomCheckBoxTile(
                                    checkBoxStatus: comidaOptions ==
                                        SelectOptionFromCategory1.todo,
                                    checkBoxTileName: "Todo",
                                    onCheckboxClick: (value) {
                                      if (value != null &&
                                          value != false) {
                                        setComidaOptionSelected(
                                            SelectOptionFromCategory1
                                                .todo);
                                      } else {
                                        setComidaOptionSelected(null);
                                      }
                                    }),
                                CustomCheckBoxTile(
                                    checkBoxStatus: comidaOptions ==
                                        SelectOptionFromCategory1
                                            .bastante,
                                    checkBoxTileName: "Bastante",
                                    onCheckboxClick: (value) {
                                      if (value != null &&
                                          value != false) {
                                        setComidaOptionSelected(
                                            SelectOptionFromCategory1
                                                .bastante);
                                      } else {
                                        setComidaOptionSelected(null);
                                      }
                                    }),
                                CustomCheckBoxTile(
                                    checkBoxStatus: comidaOptions ==
                                        SelectOptionFromCategory1.poco,
                                    checkBoxTileName: "Poco",
                                    onCheckboxClick: (value) {
                                      if (value != null &&
                                          value != false) {
                                        setComidaOptionSelected(
                                            SelectOptionFromCategory1
                                                .poco);
                                      } else {
                                        setComidaOptionSelected(null);
                                      }
                                    }),
                                CustomCheckBoxTile(
                                    checkBoxStatus: comidaOptions ==
                                        SelectOptionFromCategory1.nada,
                                    checkBoxTileName: "Nada",
                                    onCheckboxClick: (value) {
                                      if (value != null &&
                                          value != false) {
                                        setComidaOptionSelected(
                                            SelectOptionFromCategory1
                                                .nada);
                                      } else {
                                        setComidaOptionSelected(null);
                                      }
                                    }),

                              ],
                            ),
                            const SizedBox(height: 10,),


                            //aseo
                            Text(
                              "Aseo",
                              style: labelTextStyle.copyWith(
                                  fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 5,),
                            Row(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                CustomCheckBoxTile(
                                    checkBoxStatus:
                                    selectedAseoOptions.contains(
                                        SelectOptionFromCategory3
                                            .pipi),
                                    checkBoxTileName: "Pipí",
                                    onCheckboxClick: (value) {
                                      if (value != null &&
                                          value != false) {
                                        addSelectedAseoOption(
                                            SelectOptionFromCategory3
                                                .pipi);
                                      } else {
                                        removeSelectedAseoOption(
                                            SelectOptionFromCategory3
                                                .pipi);
                                      }
                                    }),
                                CustomCheckBoxTile(
                                    checkBoxStatus:
                                    selectedAseoOptions.contains(
                                        SelectOptionFromCategory3
                                            .caca),
                                    checkBoxTileName: "Caca",
                                    onCheckboxClick: (value) {
                                      if (value != null &&
                                          value != false) {
                                        addSelectedAseoOption(
                                            SelectOptionFromCategory3
                                                .caca);
                                      } else {
                                        removeSelectedAseoOption(
                                            SelectOptionFromCategory3
                                                .caca);
                                      }
                                    }),

                                CustomCheckBoxTile(
                                  checkBoxStatus: suenoOptions ==
                                      SelectOptionFromCategory2.si,
                                  checkBoxTileName: "Poco",
                                  onCheckboxClick: (value) {
                                    if (value != null &&
                                        value != false) {
                                      setSuenoOptionSelected(
                                          SelectOptionFromCategory2
                                              .si);
                                    } else {
                                      setSuenoOptionSelected(null);
                                    }
                                  },
                                  hide: true,
                                ),
                                CustomCheckBoxTile(
                                  checkBoxStatus: suenoOptions ==
                                      SelectOptionFromCategory2.no,
                                  checkBoxTileName: "Nada",
                                  onCheckboxClick: (value) {
                                    if (value != null &&
                                        value != false) {
                                      setSuenoOptionSelected(
                                          SelectOptionFromCategory2
                                              .no);
                                    } else {
                                      setSuenoOptionSelected(null);
                                    }
                                  },
                                  hide: true,
                                ),                              ],
                            ),
                            const SizedBox(height: 10,),


                            //sueno
                            Text(
                              "Sueño",
                              style: labelTextStyle.copyWith(
                                  fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 5,),
                            Row(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                CustomCheckBoxTile(
                                    checkBoxStatus: suenoOptions ==
                                        SelectOptionFromCategory2.si,
                                    checkBoxTileName: "Si   ",
                                    onCheckboxClick: (value) {
                                      if (value != null &&
                                          value != false) {
                                        setSuenoOptionSelected(
                                            SelectOptionFromCategory2
                                                .si);
                                      } else {
                                        setSuenoOptionSelected(null);
                                      }
                                    }),
                                CustomCheckBoxTile(
                                    checkBoxStatus: suenoOptions ==
                                        SelectOptionFromCategory2.no,
                                    checkBoxTileName: "No      ",
                                    onCheckboxClick: (value) {
                                      if (value != null &&
                                          value != false) {
                                        setSuenoOptionSelected(
                                            SelectOptionFromCategory2
                                                .no);
                                      } else {
                                        setSuenoOptionSelected(null);
                                      }
                                    }),

                                CustomCheckBoxTile(
                                    checkBoxStatus: suenoOptions ==
                                        SelectOptionFromCategory2.si,
                                    checkBoxTileName: "Poco",
                                    onCheckboxClick: (value) {
                                      if (value != null &&
                                          value != false) {
                                        setSuenoOptionSelected(
                                            SelectOptionFromCategory2
                                                .si);
                                      } else {
                                        setSuenoOptionSelected(null);
                                      }
                                    },
                                    hide: true,
                                ),
                                CustomCheckBoxTile(
                                    checkBoxStatus: suenoOptions ==
                                        SelectOptionFromCategory2.no,
                                    checkBoxTileName: "Nada",
                                    onCheckboxClick: (value) {
                                      if (value != null &&
                                          value != false) {
                                        setSuenoOptionSelected(
                                            SelectOptionFromCategory2
                                                .no);
                                      } else {
                                        setSuenoOptionSelected(null);
                                      }
                                    },
                                  hide: true,
                                ),
                              ],
                            ),
                          ],
                        ),

                    const SizedBox(
                          height: 10,
                        ),

                    Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "asRpt".tr,
                              style: labelTextStyle,
                            ),
                            GestureDetector(
                              onTap: () {
                                showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        content: Wrap(
                                          children: [
                                            SizedBox(
                                              height: 100,
                                              child: Center(
                                                child: ScrollConfiguration(
                                                  behavior:
                                                      const ScrollBehavior()
                                                          .copyWith(
                                                              overscroll:
                                                                  false),
                                                  child: ListView.builder(
                                                      itemCount: widget
                                                          .listOfParent!.length,
                                                      itemBuilder:
                                                          (ctx, index) {
                                                        TempParentModel
                                                            parentDetail =
                                                            widget.listOfParent![
                                                                index];
                                                        return Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                              parentDetail.name,
                                                              style: const TextStyle(
                                                                  fontFamily:
                                                                      "Outfit",
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color: AppColors
                                                                      .secondary,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              parentDetail
                                                                  .email,
                                                              style: TextStyle(
                                                                  fontFamily:
                                                                      "Outfit",
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400,
                                                                  // color: AppColors
                                                                  //     .secondary
                                                                  //     .withOpacity(
                                                                  //         0.5),
                                                                  color: AppColors.secondary.withValues(alpha: 0.5),
                                                                  fontSize: 14),
                                                            )
                                                          ],
                                                        );
                                                      }),
                                                ),
                                              ),
                                            )
                                          ],
                                        ),
                                      );
                                    });
                              },
                              child: Text(
                                "asPrtV".tr,
                                style: labelTextStyle,
                              ),
                            )
                          ],
                        ),

                    Container(
                          width: MediaQuery.of(context).size.width,
                          margin: const EdgeInsets.only(top: 10, bottom: 10),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              // color: AppColors.primary.withOpacity(0.05)
                            color: AppColors.primary.withValues(alpha: 0.05)
                          ),
                          padding: const EdgeInsets.only(
                              top: 5, left: 10, right: 5, bottom: 5),
                          height: 300,
                          child: ScrollConfiguration(
                            behavior: const ScrollBehavior()
                                .copyWith(overscroll: false),
                            child: isLoading == true
                                ? const SizedBox.shrink()
                                : subSlotData.isEmpty
                                    ? Center(
                                        child: Text(
                                          'asNoSlot'.tr,
                                          style: CustomStyle.name.copyWith(
                                              color: AppColors.secondary),
                                        ),
                                      )
                                    : ListView.separated(
                                        itemBuilder: (context, index) {
                                          SubSlotData subSlotDataModel =
                                              subSlotData[index];
                                          return Column(
                                            children: [
                                              SizedBox(
                                                width: MediaQuery.of(context)
                                                    .size
                                                    .width,
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      "${subSlotDataModel.begintime} - ${subSlotDataModel.endtime}\t${subSlotDataModel.subName}",
                                                      style: TextStyle(
                                                          fontFamily: "Outfit",
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          fontSize: 15,
                                                          // color: AppColors
                                                          //     .secondary
                                                          //     .withOpacity(
                                                          //         0.4)
                                                          color: AppColors.secondary.withValues(alpha: 0.4)
                                                      ),
                                                    ),
                                                    Switch(
                                                      activeThumbColor:
                                                          AppColors.primary,
                                                      // inactiveThumbColor:
                                                      //     AppColors.secondary
                                                      //         .withOpacity(0.4),
                                                      inactiveThumbColor: AppColors.secondary.withValues(alpha: 0.4),
                                                      // inactiveTrackColor:
                                                      //     AppColors.secondary
                                                      //         .withOpacity(0.4),
                                                      inactiveTrackColor: AppColors.secondary.withValues(alpha: 0.4),
                                                      value: _slotValue[index],
                                                      onChanged: (x) {
                                                        setState(() {
                                                          _slotValue[index] = x;
                                                        });
                                                      },
                                                    )
                                                  ],
                                                ),
                                              ),
                                              Container(
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                  color: AppColors.white,
                                                ),
                                                child: TextField(
                                                  controller:
                                                      _controllers![index],
                                                  decoration: InputDecoration(
                                                    border: OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5),
                                                        borderSide:
                                                            BorderSide.none),
                                                  ),
                                                  cursorColor:
                                                      AppColors.primary,
                                                  keyboardType:
                                                      TextInputType.multiline,
                                                  maxLines: 2,
                                                ),
                                              )
                                            ],
                                          );
                                        },
                                        itemCount: subSlotData.length,
                                        separatorBuilder:
                                            (BuildContext context, int index) {
                                          return const SizedBox(
                                            height: 10,
                                          );
                                        },
                                      ),
                          ),
                        ),
                    Text(
                      "asAtch".tr,
                      style: labelTextStyle,
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    GestureDetector(
                      onTap: () {
                        pickFile();
                      },
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        height: 60,
                        padding: const EdgeInsets.only(left: 10),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            // color: AppColors.primary.withOpacity(0.05)
                            color: AppColors.primary.withValues(alpha: 0.05)
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: AutoSizeText(
                            fileName != "asChoose".tr
                                ? fileName.split("/").last
                                : fileName,
                            style: labelTextStyle.copyWith(
                                fontSize: 18,
                                // color: AppColors.secondary.withOpacity(0.4)
                                color: AppColors.secondary.withValues(alpha: 0.4)
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_subject.text.isEmpty) {
                            Fluttertoast.showToast(msg: "please enter text");
                          } else {
                            setState(() {
                              isLoading = true;
                            });
                            sendReportMessageOfStudent();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            elevation: 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "asSd".tr,
                              style: labelTextStyle.copyWith(
                                  color: AppColors.white),
                            ),
                            const SizedBox(
                              width: 10,
                            ),
                            const Icon(Icons.arrow_forward)
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Visibility(
                  visible: isLoading,
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    height: MediaQuery.of(context).size.height,
                    color: Colors.black54,
                    child: const Center(
                      child: LoadingLayout(),
                    ),
                  ))
            ],
          ),
        ),
      ),
    );
  }

  //this will pick single file from mobile.
  //any type of file can be selected.
  void pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
    );
    if (result == null) {
      Fluttertoast.showToast(msg: "");
    } else {
      setState(() {
        fileName = result.files.single.path!;
        isFileSelected = 1;
      });
      // File file = File(result.files.single.path);
    }
  }

  //this will get subslot list
  void getSubSlotList() async {
    // ApiClass apiClass = ApiClass();
    // SessionManagement sessionManagement = SessionManagement();
    // Assistant assistant = await sessionManagement.getAssistantDetail();


    AssistantData? assistant = AppSharedPreferences.getAssistantLoggedInData();
    String token = AppSharedPreferences.getBasicAthToken() ?? "";


    dynamic response = await ApiClass().getSubSlotList(
        token, widget.classId!, getDay(), assistant?.cookie ?? "");
    if (response['status']) {
      SubSlotModel subSlotModel = SubSlotModel.fromJson(response);
      setState(() {
        subSlotData = subSlotModel.data;
        _slotValue = List.generate(subSlotData.length, (index) => false);
        _controllers = List.generate(
            subSlotData.length, (index) => TextEditingController());
        isLoading = false;
      });
    }

    else {
      // Failed failed = Failed.fromJson(response);
      setState(() {
        isLoading = false;
      });
    }
  }

  //this will send report message
  void sendReportMessageOfStudent() async {
    // ApiClass apiClass = ApiClass();
    // SessionManagement sessionManagement = SessionManagement();
    // Assistant assistant = await sessionManagement.getAssistantDetail();

    AssistantData? assistant = AppSharedPreferences.getAssistantLoggedInData();
    String token = AppSharedPreferences.getBasicAthToken() ?? "";
    String senderId = assistant?.id ?? "";
    dynamic res = await ApiClass().sendStudentReport(
        token: token,
        senderId: senderId,
        studentId: widget.studentId!,
        slotValue: _slotValue,
        controller: _controllers,
        subSlotData: subSlotData,
        subject: _subject.text,
        message: _message.text,
        day: getDay().toString(),
        attachment: isFileSelected == 0 ? "" : fileName,
        cookie: assistant?.cookie ?? "",
        desayuno: desayunoCategorySelected,
        merienda: meriendaOptions,
        aseo: selectedAseoOptions,
        comida: comidaOptions,
        sueno: suenoOptions);
    if (res['status']) {
      Fluttertoast.showToast(msg: 'assistantToParent'.tr);
      setState(() {
        isLoading = false;
      });
      back();
    } else {
      Fluttertoast.showToast(msg: res['message']);
      setState(() {
        isLoading = false;
      });
    }
  }

  void back() {
    // Navigator.pushAndRemoveUntil(
    //     context,
    //     MaterialPageRoute(
    //         builder: (context) => const AssistantScreen(
    //               currentIndex: 0,
    //             )),
    //     (route) => false);
    Get.back();

  }

  int getDay() {
    //for monday it will 1
    return DateTime.now().weekday;
  }
}

class CustomCheckBoxTile extends StatelessWidget {
  final bool checkBoxStatus;
  final String checkBoxTileName;
  final Function(bool?) onCheckboxClick;
  final bool? hide;

  const CustomCheckBoxTile(
      {super.key,
      required this.checkBoxStatus,
      required this.checkBoxTileName,
      required this.onCheckboxClick, this.hide});

  @override
  Widget build(BuildContext context) {
    return Opacity(
        opacity: hide == null ? 1.0 : 0.0,
        child: Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Checkbox(
              value: checkBoxStatus,
              activeColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2)
              ),
              onChanged: onCheckboxClick),
        ),
        const SizedBox(
          width: 5,
        ),
        Text(
          checkBoxTileName,
          style: CustomStyle.txtvalue1,
        )
      ],
    ));
  }
}

class CustomRowOptions extends StatefulWidget {
  final String titleName;
  final int numberOfOption;
  final SelectOptionFromCategory1? selectedOption;
  final SelectOptionFromCategory2? selectedSuenoOption;
  final SelectOptionFromCategory3? selectedAseoOption;

  const CustomRowOptions(
      {super.key,
      required this.titleName,
      required this.numberOfOption,
      this.selectedOption,
      this.selectedSuenoOption,
      this.selectedAseoOption});

  @override
  State<CustomRowOptions> createState() => _CustomRowOptionsState();
}

class _CustomRowOptionsState extends State<CustomRowOptions> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          widget.titleName,
          style: const TextStyle(
              fontFamily: "Outfit",
              fontWeight: FontWeight.w600,
              fontSize: 18,
              color: Colors.black),
        ),
        const Expanded(child: SizedBox()),
        Text(
          ":",
          style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.black,
              fontSize: widget.numberOfOption == 2 ? 22 : 24),
        ),
        const Expanded(child: SizedBox()),
        Visibility(
            visible: widget.selectedOption != null,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    CustomCheckBoxTile(
                        checkBoxStatus: widget.selectedOption ==
                            SelectOptionFromCategory1.todo,
                        checkBoxTileName: "Todo",
                        onCheckboxClick: (value) {
                          setState(() {
                            widget.selectedOption ==
                                SelectOptionFromCategory1.todo;
                          });
                        }),
                    CustomCheckBoxTile(
                        checkBoxStatus: widget.selectedOption ==
                            SelectOptionFromCategory1.bastante,
                        checkBoxTileName: "Bastante",
                        onCheckboxClick: (value) {
                          setState(() {
                            widget.selectedOption ==
                                SelectOptionFromCategory1.bastante;
                          });
                        }),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    CustomCheckBoxTile(
                        checkBoxStatus: widget.selectedOption ==
                            SelectOptionFromCategory1.poco,
                        checkBoxTileName: "Poco",
                        onCheckboxClick: (value) {
                          setState(() {
                            widget.selectedOption ==
                                SelectOptionFromCategory1.poco;
                          });
                        }),
                    CustomCheckBoxTile(
                        checkBoxStatus: widget.selectedOption ==
                            SelectOptionFromCategory1.nada,
                        checkBoxTileName: "Nada",
                        onCheckboxClick: (value) {
                          setState(() {
                            widget.selectedOption ==
                                SelectOptionFromCategory1.nada;
                          });
                        }),
                  ],
                ),
              ],
            )),
        Visibility(
            visible: widget.selectedAseoOption != null,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    CustomCheckBoxTile(
                        checkBoxStatus: false,
                        checkBoxTileName: "Pipi",
                        onCheckboxClick: (value) {}),
                    CustomCheckBoxTile(
                        checkBoxStatus: false,
                        checkBoxTileName: "Caca",
                        onCheckboxClick: (value) {}),
                  ],
                ),
              ],
            )),
        Visibility(
            visible: widget.selectedAseoOption != null,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    CustomCheckBoxTile(
                        checkBoxStatus: false,
                        checkBoxTileName: "Si",
                        onCheckboxClick: (value) {}),
                    CustomCheckBoxTile(
                        checkBoxStatus: false,
                        checkBoxTileName: "Na",
                        onCheckboxClick: (value) {}),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    CustomCheckBoxTile(
                        checkBoxStatus: false,
                        checkBoxTileName: "Poco",
                        onCheckboxClick: (value) {}),
                    CustomCheckBoxTile(
                        checkBoxStatus: false,
                        checkBoxTileName: "Nada",
                        onCheckboxClick: (value) {}),
                  ],
                ),
              ],
            )),
      ],
    );
  }
}
