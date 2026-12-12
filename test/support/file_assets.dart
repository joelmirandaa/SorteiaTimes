import 'dart:io';

import 'package:flutter/services.dart';
import 'package:sorteia_time/features/report/application/report_assets.dart';

ByteData _bytes(String path) =>
    ByteData.sublistView(File(path).readAsBytesSync());

/// Carrega as fontes e a logo direto de `assets/` (sem rootBundle).
ReportAssets fileReportAssets() => ReportAssets(
  interRegular: _bytes('assets/fonts/Inter-Regular.ttf'),
  interBold: _bytes('assets/fonts/Inter-Bold.ttf'),
  sairaBold: _bytes('assets/fonts/SairaCondensed-Bold.ttf'),
  sairaExtraBold: _bytes('assets/fonts/SairaCondensed-ExtraBold.ttf'),
  logo: File('assets/branding/logo.png').readAsBytesSync(),
  icon: File('assets/branding/icon.png').readAsBytesSync(),
);
