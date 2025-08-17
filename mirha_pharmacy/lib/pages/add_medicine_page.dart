import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/add_medicine_model.dart';
import '../providers/add_medicine_provider.dart';
import '../providers/add_company_provider.dart';
import '../providers/add_distributor_provider.dart';
import 'package:dropdown_search/dropdown_search.dart';

class AddMedicinePage extends StatefulWidget {
  @override
  State<AddMedicinePage> createState() => _AddMedicinePageState();
}

class _AddMedicinePageState extends State<AddMedicinePage> {
  final _nameController = TextEditingController();
  final _doseController = TextEditingController();
  String? _selectedCompany;
  String? _selectedDistributor;

  @override
  void initState() {
    super.initState();
    // Fetch companies & distributors from Firestore
    Future.microtask(() {
      Provider.of<AddCompanyProvider>(context, listen: false).fetchCompanies();
      Provider.of<AddDistributorProvider>(
        context,
        listen: false,
      ).fetchDistributors();
    });
  }

  @override
  Widget build(BuildContext context) {
    final companyProvider = Provider.of<AddCompanyProvider>(context);
    final distributorProvider = Provider.of<AddDistributorProvider>(context);
    final medicineProvider = Provider.of<AddMedicineProvider>(context);

    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        backgroundColor: Colors.green[600],
        title: const Text(
          'Add Medicine',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Medicine Name
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Medicine Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.medication, color: Colors.green[600]),
              ),
            ),
            const SizedBox(height: 16),

            // Medicine Dose
            TextField(
              controller: _doseController,
              decoration: InputDecoration(
                labelText: 'Medicine Dose',
                hintText: 'e.g., 500mg, 10ml',
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.local_pharmacy,
                  color: Colors.green[600],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Company Dropdown (Searchable)
            DropdownSearch<String>(
              items: companyProvider.companies
                  .map((c) => c.companyName)
                  .toList(),
              selectedItem: _selectedCompany,
              dropdownDecoratorProps: DropDownDecoratorProps(
                dropdownSearchDecoration: InputDecoration(
                  labelText: 'Select Company',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.business, color: Colors.green[600]),
                ),
              ),
              popupProps: PopupProps.menu(
                showSearchBox: true, // ✅ enables search
                searchFieldProps: TextFieldProps(
                  decoration: InputDecoration(
                    hintText: "Search company...",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _selectedCompany = value;
                });
              },
            ),

            SizedBox(height: 16),

            // Distributor Dropdown (Searchable)
            DropdownSearch<String>(
              items: distributorProvider.distributors
                  .map((d) => d.distributorName)
                  .toList(),
              selectedItem: _selectedDistributor,
              dropdownDecoratorProps: DropDownDecoratorProps(
                dropdownSearchDecoration: InputDecoration(
                  labelText: 'Select Distributor',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(
                    Icons.local_shipping,
                    color: Colors.green[600],
                  ),
                ),
              ),
              popupProps: PopupProps.menu(
                showSearchBox: true,
                searchFieldProps: TextFieldProps(
                  decoration: InputDecoration(
                    hintText: "Search distributor...",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _selectedDistributor = value;
                });
              },
            ),

            const SizedBox(height: 20),

            // Add Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _addMedicine(medicineProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Add Medicine',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addMedicine(AddMedicineProvider provider) async {
    if (_nameController.text.isEmpty ||
        _doseController.text.isEmpty ||
        _selectedCompany == null ||
        _selectedDistributor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    final newMedicine = AddMedicineModel(
      medicineName: _nameController.text.trim(),
      medicineDose: _doseController.text.trim(),
      medicineCompany: _selectedCompany!,
      medicineDistributor: _selectedDistributor!,
    );

    await provider.addMedicine(newMedicine);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Medicine added successfully!')),
    );

    _nameController.clear();
    _doseController.clear();
    setState(() {
      _selectedCompany = null;
      _selectedDistributor = null;
    });
  }
}
