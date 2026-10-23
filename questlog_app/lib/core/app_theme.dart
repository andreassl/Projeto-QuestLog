import 'package:flutter/material.dart';

const kOrange = Color(0xFFFF6B1A);
const kBlue = Color(0xFF29B6F6);
const kBg = Color(0xFF0B0D12);
const kCard = Color(0xFF11141B);
const kBorder = Color(0xFF222733);
const kTextMuted = Color(0xFF8A90A0);

final ThemeData appTheme = ThemeData(
  brightness: Brightness.dark,
  fontFamily: 'Roboto',
  scaffoldBackgroundColor: kBg,
  colorScheme: ColorScheme.fromSeed(
    seedColor: kOrange,
    brightness: Brightness.dark,
  ).copyWith(primary: kOrange, secondary: kBlue, surface: kCard),
);
