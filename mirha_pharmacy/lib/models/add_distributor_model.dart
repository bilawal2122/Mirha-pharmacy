class AddDistributorModel {
  String? id; // Nullable until Firestore assigns one
  String distributorName;
  String distributorPhone;
  String deliveryDays;

  AddDistributorModel({
    this.id,
    required this.distributorName,
    required this.distributorPhone,
    required this.deliveryDays,
  });

  Map<String, dynamic> toMap() {
    return {
      'distributor_name': distributorName,
      'distributor_phone': distributorPhone,
      'delivery_days': deliveryDays,
    };
  }

  factory AddDistributorModel.fromMap(Map<String, dynamic> map, String id) {
    return AddDistributorModel(
      id: id,
      distributorName: map['distributor_name'] ?? '',
      distributorPhone: map['distributor_phone'] ?? '',
      deliveryDays: map['delivery_days'] ?? '',
    );
  }
}
