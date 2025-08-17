import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/add_medicine_provider.dart';
import '../models/add_medicine_model.dart';
import '../models/order_model.dart';
import '../providers/order_provider.dart';

class SearchMedicinePage extends StatefulWidget {
  @override
  _SearchMedicinePageState createState() => _SearchMedicinePageState();
}

class _SearchMedicinePageState extends State<SearchMedicinePage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  // ✅ Track selected medicines (id → MedicineOrder)
  final Map<String, MedicineOrder> _selectedMedicines = {};

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => Provider.of<AddMedicineProvider>(
        context,
        listen: false,
      ).fetchMedicines(),
    );
  }

  List<AddMedicineModel> _filterMedicines(List<AddMedicineModel> all) {
    if (_searchQuery.isEmpty) return all;
    final q = _searchQuery.toLowerCase();
    return all.where((m) {
      return m.medicineName.toLowerCase().contains(q) ||
          m.medicineDose.toLowerCase().contains(q) ||
          m.medicineCompany.toLowerCase().contains(q) ||
          m.medicineDistributor.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _askQuantityDialog(AddMedicineModel medicine) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Enter Quantity"),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: "Enter quantity"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx, controller.text.trim());
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        _selectedMedicines[medicine.id] = MedicineOrder(
          name: medicine.medicineName,
          dose: medicine.medicineDose,
          quantity: result,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final medicineProvider = Provider.of<AddMedicineProvider>(context);
    final allMedicines = medicineProvider.medicines;
    final filteredMedicines = _filterMedicines(allMedicines);

    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        backgroundColor: Colors.green[600],
        title: const Text(
          'Search Medicine',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(color: Colors.white),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search medicines...',
                prefixIcon: Icon(Icons.search, color: Colors.green[600]),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),

          // Medicine List
          Expanded(
            child: allMedicines.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : filteredMedicines.isEmpty
                ? _noResultsWidget()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredMedicines.length,
                    itemBuilder: (context, index) {
                      final medicine = filteredMedicines[index];
                      final isSelected = _selectedMedicines.containsKey(
                        medicine.id,
                      );
                      final selectedMed = _selectedMedicines[medicine.id];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          leading: Checkbox(
                            value: isSelected,
                            activeColor: Colors.green[600],
                            onChanged: (v) async {
                              if (v == true) {
                                await _askQuantityDialog(medicine);
                              } else {
                                setState(() {
                                  _selectedMedicines.remove(medicine.id);
                                });
                              }
                            },
                          ),
                          title: Text(
                            '${medicine.medicineName} ${medicine.medicineDose}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.green[800],
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                medicine.medicineCompany,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              Text(
                                medicine.medicineDistributor,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              if (isSelected && selectedMed != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    "Qty: ${selectedMed.quantity}",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.green[700],
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),

                          // ✅ NEW: Edit button
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.green,
                              size: 20,
                            ),
                            onPressed: () async {
                              final nameController = TextEditingController(
                                text: medicine.medicineName,
                              );
                              final doseController = TextEditingController(
                                text: medicine.medicineDose,
                              );
                              final companyController = TextEditingController(
                                text: medicine.medicineCompany,
                              );
                              final distributorController =
                                  TextEditingController(
                                    text: medicine.medicineDistributor,
                                  );

                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text("Edit Medicine"),
                                  content: SingleChildScrollView(
                                    child: Column(
                                      children: [
                                        TextField(
                                          controller: nameController,
                                          decoration: const InputDecoration(
                                            labelText: "Medicine Name",
                                          ),
                                        ),
                                        TextField(
                                          controller: doseController,
                                          decoration: const InputDecoration(
                                            labelText: "Dose",
                                          ),
                                        ),
                                        TextField(
                                          controller: companyController,
                                          decoration: const InputDecoration(
                                            labelText: "Company",
                                          ),
                                        ),
                                        TextField(
                                          controller: distributorController,
                                          decoration: const InputDecoration(
                                            labelText: "Distributor",
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: const Text("Cancel"),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                      ),
                                      child: const Text("Save"),
                                    ),
                                  ],
                                ),
                              );

                              if (confirm == true) {
                                final updated = AddMedicineModel(
                                  id: medicine.id,
                                  medicineName: nameController.text.trim(),
                                  medicineDose: doseController.text.trim(),
                                  medicineCompany: companyController.text
                                      .trim(),
                                  medicineDistributor: distributorController
                                      .text
                                      .trim(),
                                );

                                await Provider.of<AddMedicineProvider>(
                                  context,
                                  listen: false,
                                ).updateMedicine(updated);

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Medicine updated successfully",
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            },
                          ),

                          // ✅ Delete on long press (already there)
                          onLongPress: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text("Delete Medicine"),
                                content: Text(
                                  "Are you sure you want to delete '${medicine.medicineName}'?",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text("Cancel"),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                    ),
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text("Delete"),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true) {
                              await Provider.of<AddMedicineProvider>(
                                context,
                                listen: false,
                              ).deleteMedicine(medicine.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "'${medicine.medicineName}' deleted",
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      // ✅ Confirm FAB
      floatingActionButton: _selectedMedicines.isNotEmpty
          ? FloatingActionButton.extended(
              backgroundColor: Colors.green[600],
              icon: const Icon(Icons.check, color: Colors.white),
              label: const Text(
                'Confirm',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () async {
                final orderProvider = Provider.of<OrderProvider>(
                  context,
                  listen: false,
                );

                // Group medicines by distributor
                final Map<String, List<MedicineOrder>> groupedByDistributor =
                    {};
                for (var medEntry in _selectedMedicines.entries) {
                  final med = medEntry.value;
                  final distributor = allMedicines
                      .firstWhere((m) => m.id == medEntry.key)
                      .medicineDistributor;

                  groupedByDistributor.putIfAbsent(distributor, () => []);
                  groupedByDistributor[distributor]!.add(med);
                }

                // Create an order for each distributor
                for (var entry in groupedByDistributor.entries) {
                  final distributor = entry.key;
                  final meds = entry.value;

                  final order = OrderModel(
                    orderNumber:
                        "ORD-${DateFormat('yyyyMMddHHmmss').format(DateTime.now())}",
                    status: "active",
                    date: DateTime.now(),
                    company: allMedicines
                        .firstWhere((m) => m.medicineDistributor == distributor)
                        .medicineCompany,
                    distributor: distributor,
                    medicines: meds,
                  );

                  await orderProvider.addOrder(order);
                }

                // Clear selection after order creation
                setState(() {
                  _selectedMedicines.clear();
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "Orders created for ${groupedByDistributor.keys.length} distributor(s)",
                    ),
                    backgroundColor: Colors.green[600],
                  ),
                );
              },
            )
          : null,
    );
  }

  Widget _noResultsWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No medicines found',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
