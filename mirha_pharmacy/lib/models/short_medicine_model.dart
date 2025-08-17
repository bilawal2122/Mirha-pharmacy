class ShortMedicineModel {
  String id; // Firestore doc ID
  String medicineName;
  String medicineDose;
  String additionalInfo;
  DateTime date; // For grouping & sorting

  ShortMedicineModel({
    this.id = '',
    required this.medicineName,
    required this.medicineDose,
    required this.additionalInfo,
    required this.date,
  });

  // Convert to Firestore Map
  Map<String, dynamic> toMap() {
    return {
      'medicine_name': medicineName,
      'medicine_dose': medicineDose,
      'additional_info': additionalInfo,
      'date': date.toIso8601String(),
    };
  }

  // Create model from Firestore
  factory ShortMedicineModel.fromMap(Map<String, dynamic> map, String docId) {
    return ShortMedicineModel(
      id: docId,
      medicineName: map['medicine_name'] ?? '',
      medicineDose: map['medicine_dose'] ?? '',
      additionalInfo: map['additional_info'] ?? '',
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
    );
  }
}
