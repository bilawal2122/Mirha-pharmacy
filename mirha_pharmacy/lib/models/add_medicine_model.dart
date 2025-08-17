class AddMedicineModel {
  String id; // Firestore document ID for update/delete
  String medicineName;
  String medicineDose;
  String medicineCompany;
  String medicineDistributor;

  AddMedicineModel({
    this.id = '',
    required this.medicineName,
    required this.medicineDose,
    required this.medicineCompany,
    required this.medicineDistributor,
  });

  /// Convert model to Firestore Map
  Map<String, dynamic> toMap() {
    return {
      'medicine_name': medicineName,
      'medicine_dose': medicineDose,
      'medicine_company': medicineCompany,
      'medicine_distributor': medicineDistributor,
    };
  }

  /// Create model from Firestore Document
  factory AddMedicineModel.fromMap(Map<String, dynamic> map, String docId) {
    return AddMedicineModel(
      id: docId,
      medicineName: map['medicine_name'] ?? '',
      medicineDose: map['medicine_dose'] ?? '',
      medicineCompany: map['medicine_company'] ?? '',
      medicineDistributor: map['medicine_distributor'] ?? '',
    );
  }
}
