import 'package:flutter/material.dart';

class AppDimens {
  AppDimens._();
  static const double small = 8;
  static const double medium = 16;
  static const double large = 24;
  static const double extraLarge = 32;
  static Size size (BuildContext context){
    return MediaQuery.sizeOf(context);
  }
}