import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/add_distributor_model.dart';
import '../providers/add_distributor_provider.dart';
import '../providers/add_company_provider.dart'; // ✅ CHANGE

class AddDistributorPage extends StatefulWidget {
  @override
  _AddDistributorPageState createState() => _AddDistributorPageState();
}

class _AddDistributorPageState extends State<AddDistributorPage> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _daysController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // ✅ CHANGE: Fetch companies and distributors when page loads
    Future.microtask(() {
      context.read<AddCompanyProvider>().fetchCompanies();
      context.read<AddDistributorProvider>().fetchDistributors();
    });
  }

  @override
  Widget build(BuildContext context) {
    final companyProvider = context.watch<AddCompanyProvider>(); // ✅ CHANGE
    final distributorProvider = context
        .watch<AddDistributorProvider>(); // ✅ CHANGE

    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        backgroundColor: Colors.green[600],
        title: Text('Add Distributor', style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Distributor Name
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Distributor Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person, color: Colors.green[600]),
              ),
            ),
            SizedBox(height: 16),

            // Phone Field
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone, color: Colors.green[600]),
              ),
            ),
            SizedBox(height: 16),

            // Delivery Days
            TextField(
              controller: _daysController,
              decoration: InputDecoration(
                labelText: 'Delivery Days',
                hintText: 'e.g., Monday, Wednesday, Friday',
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.calendar_today,
                  color: Colors.green[600],
                ),
              ),
            ),
            SizedBox(height: 16),

            // Add Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _addDistributor, // ✅ CHANGE: Connect to provider
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Add Distributor',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
            SizedBox(height: 20),

            // ✅ CHANGE: Distributor List with edit/delete
            Text(
              "Distributors",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            ...distributorProvider.distributors.map((dist) {
              return Card(
                child: ListTile(
                  title: Text(dist.distributorName),
                  subtitle: Text(
                    "${dist.distributorPhone} • ${dist.deliveryDays}",
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _editDistributor(dist),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () =>
                            distributorProvider.deleteDistributor(dist.id!),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  // ✅ CHANGE: Add distributor via provider
  void _addDistributor() {
    if (_nameController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _daysController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    final distributor = AddDistributorModel(
      id: '', // Firestore will generate
      distributorName: _nameController.text.trim(),
      distributorPhone: _phoneController.text.trim(),
      // distributorCompany: _selectedCompany!,
      deliveryDays: _daysController.text.trim(),
    );

    context.read<AddDistributorProvider>().addDistributor(distributor);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Distributor added successfully!')));

    _clearFields();
  }

  // ✅ CHANGE: Edit distributor
  void _editDistributor(AddDistributorModel dist) {
    _nameController.text = dist.distributorName;
    _phoneController.text = dist.distributorPhone;
    // _selectedCompany = dist.distributorCompany;
    _daysController.text = dist.deliveryDays;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Edit Distributor"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: _phoneController,
              decoration: InputDecoration(labelText: "Phone"),
            ),
            TextField(
              controller: _daysController,
              decoration: InputDecoration(labelText: "Delivery Days"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              final updatedDist = AddDistributorModel(
                id: dist.id,
                distributorName: _nameController.text.trim(),
                distributorPhone: _phoneController.text.trim(),
                // distributorCompany: _selectedCompany!,
                deliveryDays: _daysController.text.trim(),
              );
              context.read<AddDistributorProvider>().updateDistributor(
                updatedDist,
              );
              Navigator.pop(ctx);
              _clearFields();
            },
            child: Text("Update"),
          ),
        ],
      ),
    );
  }

  void _clearFields() {
    _nameController.clear();
    _phoneController.clear();
    _daysController.clear();
  }
}
