import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/add_company_model.dart';

class AddCompanyProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<AddCompanyModel> _companies = [];

  List<AddCompanyModel> get companies => _companies;

  /// Add new company
  Future<void> addCompany(String companyName) async {
    try {
      DocumentReference docRef = await _firestore.collection('companies').add({
        'company_name': companyName,
      });

      _companies.add(AddCompanyModel(id: docRef.id, companyName: companyName));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding company: $e');
    }
  }

  /// Fetch companies
  Future<void> fetchCompanies() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('companies').get();
      _companies = snapshot.docs.map((doc) {
        return AddCompanyModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching companies: $e');
    }
  }

  /// Update company
  Future<void> updateCompany(String id, String newName) async {
    try {
      await _firestore.collection('companies').doc(id).update({
        'company_name': newName,
      });

      int index = _companies.indexWhere((c) => c.id == id);
      if (index != -1) {
        _companies[index] = AddCompanyModel(id: id, companyName: newName);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating company: $e');
    }
  }

  /// Delete company
  Future<void> deleteCompany(String id) async {
    try {
      await _firestore.collection('companies').doc(id).delete();
      _companies.removeWhere((c) => c.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting company: $e');
    }
  }
}
