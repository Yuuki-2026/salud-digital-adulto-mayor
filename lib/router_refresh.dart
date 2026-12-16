import 'dart:async';
import 'package:flutter/foundation.dart';

class RouterRefresh extends ChangeNotifier {
  RouterRefresh(Stream<Object> cambios) {
    _sub = cambios.listen((_) => notifyListeners());
  }
  late final StreamSubscription<Object> _sub;
  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
