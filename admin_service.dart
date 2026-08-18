import 'package:cloud_firestore/cloud_firestore.dart';

class AdminService {
  final db = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> products() =>
      db.collection('products').orderBy('createdAt', descending: true).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> orders() =>
      db.collection('orders').orderBy('createdAt', descending: true).snapshots();

  Future<void> addProduct({
    required String name,
    required int price,
    required int stock,
    required String unit,
    required String category,
    String imageUrl = '',
  }) =>
      db.collection('products').add({
        'name': name,
        'price': price,
        'stock': stock,
        'unit': unit,
        'category': category,
        'imageUrl': imageUrl,
        'active': true,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> updateProduct(String id, Map<String, dynamic> data) =>
      db.collection('products').doc(id).update(data);

  Future<void> deleteProduct(String id) =>
      db.collection('products').doc(id).delete();

  Future<void> updateOrderStatus(String id, String status) =>
      db.collection('orders').doc(id).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
}
