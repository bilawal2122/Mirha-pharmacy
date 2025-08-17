class AddCompanyModel {
  String id; // Firestore document ID for edit/delete
  String companyName;

  AddCompanyModel({required this.id, required this.companyName});

  /// Convert model to Firestore Map
  Map<String, dynamic> toMap() {
    return {'id': id, 'company_name': companyName};
  }

  /// Create model from Firestore Document
  factory AddCompanyModel.fromMap(Map<String, dynamic> map, String docId) {
    return AddCompanyModel(id: docId, companyName: map['company_name'] ?? '');
  }
}
