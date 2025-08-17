import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/order_model.dart';

class OrderProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<OrderModel> _orders = [];
  List<OrderModel> get orders => _orders;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Add Order to Firestore
  Future<void> addOrder(OrderModel order) async {
    try {
      DocumentReference docRef = await _firestore
          .collection('orders')
          .add(order.toMap());

      // update the order with Firestore doc id
      order.id = docRef.id;
      _orders.add(order);
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Error adding order: $e");
    }
  }

  /// Fetch all orders
  Future<void> fetchOrders() async {
    _isLoading = true;
    notifyListeners();

    try {
      QuerySnapshot snapshot = await _firestore
          .collection('orders')
          .orderBy('date', descending: true)
          .get();

      _orders = snapshot.docs
          .map(
            (doc) =>
                OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      debugPrint("❌ Error fetching orders: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Update an existing order
  Future<void> updateOrder(OrderModel order) async {
    try {
      await _firestore.collection('orders').doc(order.id).update(order.toMap());

      int index = _orders.indexWhere((o) => o.id == order.id);
      if (index != -1) {
        _orders[index] = order;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Error updating order: $e");
    }
  }

  /// Delete an order
  Future<void> deleteOrder(String id) async {
    try {
      await _firestore.collection('orders').doc(id).delete();
      _orders.removeWhere((o) => o.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Error deleting order: $e");
    }
  }
}
