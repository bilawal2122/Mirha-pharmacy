import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/add_medicine_model.dart';

class AddMedicineProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<AddMedicineModel> _medicines = [];

  List<AddMedicineModel> get medicines => _medicines;

  /// ✅ Fetch medicines from Firestore
  Future<void> fetchMedicines() async {
    try {
      final snapshot = await _firestore.collection('medicines').get();
      _medicines.clear();
      _medicines.addAll(
        snapshot.docs.map((doc) {
          return AddMedicineModel.fromMap(doc.data(), doc.id);
        }).toList(),
      );
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching medicines: $e");
    }
  }

  /// ✅ Add new medicine
  Future<void> addMedicine(AddMedicineModel medicine) async {
    try {
      final docRef = await _firestore
          .collection('medicines')
          .add(medicine.toMap());
      _medicines.add(
        AddMedicineModel(
          id: docRef.id,
          medicineName: medicine.medicineName,
          medicineDose: medicine.medicineDose,
          medicineCompany: medicine.medicineCompany,
          medicineDistributor: medicine.medicineDistributor,
        ),
      );
      notifyListeners();
    } catch (e) {
      debugPrint("Error adding medicine: $e");
    }
  }

  /// ✅ Delete medicine (used in LongPress)
  Future<void> deleteMedicine(String id) async {
    try {
      await _firestore.collection('medicines').doc(id).delete();
      _medicines.removeWhere((m) => m.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint("Error deleting medicine: $e");
    }
  }

  /// ✅ Update medicine
  Future<void> updateMedicine(AddMedicineModel medicine) async {
    try {
      await _firestore
          .collection('medicines')
          .doc(medicine.id)
          .update(medicine.toMap());

      final index = _medicines.indexWhere((m) => m.id == medicine.id);
      if (index != -1) {
        _medicines[index] = medicine;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error updating medicine: $e");
    }
  }
}
