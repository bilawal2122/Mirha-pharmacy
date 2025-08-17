import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for each medicine in the order
class MedicineOrder {
  String name;
  String dose;
  String quantity; // stored as String

  MedicineOrder({
    required this.name,
    required this.dose,
    required this.quantity,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'dose': dose,
      'quantity': quantity,
    };
  }

  factory MedicineOrder.fromMap(Map<String, dynamic> map) {
    return MedicineOrder(
      name: map['name']?.toString() ?? '',
      dose: map['dose']?.toString() ?? '',
      quantity: map['quantity']?.toString() ?? '',
    );
  }
}

/// Main Order model
class OrderModel {
  String id; // Firestore doc ID
  String orderNumber;
  String status; // active, pending, completed
  DateTime date;
  String company;
  String distributor;
  List<MedicineOrder> medicines; // now holds name, dose, quantity

  OrderModel({
    this.id = '',
    required this.orderNumber,
    required this.status,
    required this.date,
    required this.company,
    required this.distributor,
    required this.medicines,
  });

  Map<String, dynamic> toMap() {
    return {
      'orderNumber': orderNumber,
      'status': status,
      'date': Timestamp.fromDate(date),
      'company': company,
      'distributor': distributor,
      'medicines': medicines.map((m) => m.toMap()).toList(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parsedDate;
    if (map['date'] is Timestamp) {
      parsedDate = (map['date'] as Timestamp).toDate();
    } else if (map['date'] is String) {
      parsedDate = DateTime.tryParse(map['date']) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    List<MedicineOrder> medicineList = [];
    if (map['medicines'] != null && map['medicines'] is List) {
      medicineList = (map['medicines'] as List)
          .map((item) => MedicineOrder.fromMap(Map<String, dynamic>.from(item)))
          .toList();
    }

    return OrderModel(
      id: docId,
      orderNumber: map['orderNumber']?.toString() ?? '',
      status: map['status']?.toString() ?? 'active',
      date: parsedDate,
      company: map['company']?.toString() ?? '',
      distributor: map['distributor']?.toString() ?? '',
      medicines: medicineList,
    );
  }
}
