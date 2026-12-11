import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// A lista que rola na vertical (as abas também são um Scrollable, na
/// horizontal).
Finder get verticalList => find
    .byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    )
    .first;
