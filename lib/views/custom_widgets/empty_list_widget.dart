import 'package:colegia_atenea/utils/text_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EmptyListWidget extends StatelessWidget {
  const EmptyListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text("${'noStudentFound'.tr}.", style: CustomStyle.textValue),
    );
  }
}
