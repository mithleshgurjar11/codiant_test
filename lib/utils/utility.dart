import 'dart:async';
import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import 'app_colors.dart';

class Utility {

  Flushbar? flushBar;


  Future<void> showFlushBar({required BuildContext context, required String message, bool isError = false, bool isChange = false, Color? textColor}) async {
    if (flushBar?.isShowing() == true ||
        flushBar?.isAppearing() == true ||
        flushBar?.isHiding() == true) {
      flushBar!.dismiss();
      flushBar = null;
    }

    var color = isChange == true
        ? const Color(0xFF3FA9F4)
        : isError == true
        ? AppColors.favorite
        : AppColors.inStock;
    var icon = isError == true
        ? Icons.cancel_outlined
        : Icons.check_circle_outline_rounded;

    flushBar = Flushbar(
      flushbarPosition: FlushbarPosition.TOP,
      flushbarStyle: FlushbarStyle.FLOATING,
      backgroundColor: color.withValues(alpha: 0.16),
      borderColor: color,
      borderRadius: BorderRadius.circular(8),
      margin: const EdgeInsets.only(left: 15, right: 15),
      padding: const EdgeInsets.all(8),
      barBlur: 20,
      isDismissible: true,
      duration: const Duration(seconds: 3),
      messageText: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
           Padding(
            padding: const EdgeInsets.only(top: 2.0),
            child: Icon(icon, color: color, size: 20.0),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              textAlign: TextAlign.left,
              style: TextStyle(
                  color: textColor ?? AppColors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w400),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 3.0),
            child: Icon(
              Icons.clear,
              color: AppColors.textPrimary,
              size: 20.0,
            ),
          ),
        ],
      ),
      onStatusChanged: (status) {
        if (status == FlushbarStatus.DISMISSED) {
          flushBar = null;
        }
      },
    );

    await flushBar?.show(context);
  }


}


class AppLoader {
  static OverlayEntry? _overlayEntry;

  static void show(BuildContext context) {
    if (_overlayEntry != null) return;

    _overlayEntry = OverlayEntry(
      builder: (_) => Stack(
        children: [
          Container(
            color: Colors.transparent,
          ),
          Center(
            child: _LoaderBox(),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  static void hide() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}

class _LoaderBox extends StatelessWidget {
  const _LoaderBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.transparent,
            blurRadius: 12,
          ),
        ],
      ),
      child: customLoader(context),
    );
  }
}

Widget customLoader(BuildContext context, {Color? color, double? size}) {
  return SpinKitFadingCircle(
    color: color ?? AppColors.textPrimary,
    size: size ?? 60.0,
  );
}
