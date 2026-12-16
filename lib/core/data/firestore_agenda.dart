import 'package:cloud_firestore/cloud_firestore.dart';
import 'agenda_repository.dart';

typedef Datos = Map<String, dynamic>;

abstract class FirestoreAgenda<T> implements AgendaRepository<T> {
  FirestoreAgenda(String uid, String grupo, this.orden)
    : _items = FirebaseFirestore.instance
          .collection('usuarios')
          .doc(uid)
          .collection(grupo);
  final CollectionReference<Datos> _items;
  final String orden;
  T leer(String id, Datos datos);
  Datos escribir(T item, {required bool nuevo});
  String id(T item);
  List<T> _convertir(QuerySnapshot<Datos> resultado) => [
    for (final doc in resultado.docs) leer(doc.id, doc.data()),
  ];
  @override
  Stream<List<T>> watch() => _items.orderBy(orden).snapshots().map(_convertir);
  @override
  Future<List<T>> listar() async =>
      _convertir(await _items.orderBy(orden).get());
  @override
  Future<void> crear(T item) async {
    await _items.add(escribir(item, nuevo: true));
  }

  @override
  Future<void> actualizar(T item) =>
      _items.doc(id(item)).update(escribir(item, nuevo: false));
  @override
  Future<void> eliminar(String id) => _items.doc(id).delete();
}
