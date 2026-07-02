import 'package:flutter/widgets.dart';

bool isUrduLocale(BuildContext context) =>
    Localizations.localeOf(context).languageCode.toLowerCase() == 'ur';

String t(BuildContext context, String en, String ur) =>
    isUrduLocale(context) ? ur : en;
