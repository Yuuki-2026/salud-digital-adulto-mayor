import 'dart:async';

abstract interface class AgendaRepository<T> {
  Stream<List<T>> watch();
  Future<List<T>> listar();
  Future<void> crear(T item);
  Future<void> actualizar(T item);
  Future<void> eliminar(String id);
}

/// Un almacén por usuario y tipo, durante la ejecución de la práctica.
class AgendaMemoria<T> implements AgendaRepository<T> {
  AgendaMemoria(this.id, this.conId, this.fecha);
  final String Function(T) id;
  final T Function(T, String) conId;
  final DateTime Function(T) fecha;
  final _datos = <String, T>{};
  final _cambios = StreamController<void>.broadcast();
  int _contador = 0;
  List<T> _lista() =>
      _datos.values.toList()..sort((a, b) => fecha(a).compareTo(fecha(b)));
  @override
  Future<List<T>> listar() async => _lista();
  @override
  Stream<List<T>> watch() => Stream.multi((canal) {
    final sub = _cambios.stream.listen(
      (_) => canal.add(_lista()),
      onDone: canal.close,
    );
    canal.onCancel = sub.cancel;
    canal.add(_lista());
  });
  @override
  Future<void> crear(T item) async {
    final clave = (++_contador).toString();
    _datos[clave] = conId(item, clave);
    _cambios.add(null);
  }

  @override
  Future<void> actualizar(T item) async {
    if (!_datos.containsKey(id(item))) {
      throw StateError('Registro inexistente');
    }
    _datos[id(item)] = item;
    _cambios.add(null);
  }

  @override
  Future<void> eliminar(String id) async {
    _datos.remove(id);
    _cambios.add(null);
  }

  void dispose() => _cambios.close();
}
