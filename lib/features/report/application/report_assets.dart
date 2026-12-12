import 'package:flutter/services.dart';

/// Fontes e imagens locais usadas no PDF (nada vem da internet).
class ReportAssets {
  const ReportAssets({
    required this.interRegular,
    required this.interBold,
    required this.sairaBold,
    required this.sairaExtraBold,
    required this.logo,
    required this.icon,
  });

  final ByteData interRegular;
  final ByteData interBold;
  final ByteData sairaBold;
  final ByteData sairaExtraBold;
  final Uint8List logo;
  final Uint8List icon;

  static Future<ReportAssets> load([AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    return ReportAssets(
      interRegular: await b.load('assets/fonts/Inter-Regular.ttf'),
      interBold: await b.load('assets/fonts/Inter-Bold.ttf'),
      sairaBold: await b.load('assets/fonts/SairaCondensed-Bold.ttf'),
      sairaExtraBold: await b.load('assets/fonts/SairaCondensed-ExtraBold.ttf'),
      logo: (await b.load('assets/branding/logo.png')).buffer.asUint8List(),
      icon: (await b.load('assets/branding/icon.png')).buffer.asUint8List(),
    );
  }
}
