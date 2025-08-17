import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/add_distributor_model.dart';

class AddDistributorProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<AddDistributorModel> _distributors = [];
  List<AddDistributorModel> get distributors => _distributors;

  /// Add distributor
  Future<void> addDistributor(AddDistributorModel distributor) async {
    try {
      DocumentReference docRef = await _firestore
          .collection('distributors')
          .add(distributor.toMap());

      // Add locally for instant UI update
      _distributors.add(
        AddDistributorModel(
          id: docRef.id,
          distributorName: distributor.distributorName,
          distributorPhone: distributor.distributorPhone,
          // distributorCompany: distributor.distributorCompany,
          deliveryDays: distributor.deliveryDays,
        ),
      );

      notifyListeners();
    } catch (e) {
      debugPrint("❌ Error adding distributor: $e");
    }
  }

  /// Fetch all distributors
  Future<void> fetchDistributors() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('distributors')
          .get();

      _distributors = snapshot.docs.map((doc) {
        return AddDistributorModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();

      notifyListeners();
    } catch (e) {
      debugPrint("❌ Error fetching distributors: $e");
    }
  }

  /// Update distributor
  Future<void> updateDistributor(AddDistributorModel distributor) async {
    if (distributor.id == null) {
      debugPrint("⚠️ Cannot update: Distributor ID is null");
      return;
    }
    try {
      await _firestore
          .collection('distributors')
          .doc(distributor.id)
          .update(distributor.toMap());

      int index = _distributors.indexWhere((dist) => dist.id == distributor.id);
      if (index != -1) {
        _distributors[index] = distributor;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Error updating distributor: $e");
    }
  }

  /// Delete distributor
  Future<void> deleteDistributor(String id) async {
    try {
      await _firestore.collection('distributors').doc(id).delete();
      _distributors.removeWhere((dist) => dist.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Error deleting distributor: $e");
    }
  }
}
