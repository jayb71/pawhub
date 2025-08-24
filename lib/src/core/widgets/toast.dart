import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

void showAppToast({required String message, bool isError = false}) {
  Fluttertoast.showToast(
    msg: message,
    toastLength: Toast.LENGTH_SHORT,
    gravity: ToastGravity.BOTTOM,
    backgroundColor: isError ? AppColors.danger : AppColors.secondaryAccent,
    textColor: Colors.white,
  );
}
