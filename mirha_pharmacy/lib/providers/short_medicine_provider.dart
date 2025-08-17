import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/short_medicine_model.dart';

class ShortMedicineProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<ShortMedicineModel> _medicines = [];

  List<ShortMedicineModel> get medicines => _medicines;

  // Add medicine
  Future<void> addMedicine(ShortMedicineModel medicine) async {
    try {
      DocumentReference docRef = await _firestore
          .collection('short_medicines')
          .add(medicine.toMap());
      medicine.id = docRef.id;
      _medicines.add(medicine);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding medicine: $e');
    }
  }

  // Fetch all medicines
  Future<void> fetchMedicines() async {
    try {
      QuerySnapshot snapshot =
          await _firestore.collection('short_medicines').get();
      _medicines = snapshot.docs.map((doc) {
        return ShortMedicineModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching medicines: $e');
    }
  }

  // Update medicine
  Future<void> updateMedicine(ShortMedicineModel medicine) async {
    try {
      await _firestore
          .collection('short_medicines')
          .doc(medicine.id)
          .update(medicine.toMap());
      int index = _medicines.indexWhere((m) => m.id == medicine.id);
      if (index != -1) {
        _medicines[index] = medicine;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating medicine: $e');
    }
  }

  // Delete medicine
  Future<void> deleteMedicine(String id) async {
    try {
      await _firestore.collection('short_medicines').doc(id).delete();
      _medicines.removeWhere((m) => m.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting medicine: $e');
    }
  }
}
