import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ Added for provider usage
import '../models/add_company_model.dart'; // ✅ Import model
import '../providers/add_company_provider.dart'; // ✅ Import provider

class AddCompanyPage extends StatefulWidget {
  @override
  _AddCompanyPageState createState() => _AddCompanyPageState();
}

class _AddCompanyPageState extends State<AddCompanyPage> {
  final _companyController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        backgroundColor: Colors.green[600],
        title: Text('Add Company', style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.business, size: 80, color: Colors.green[600]),
            SizedBox(height: 40),

            TextField(
              controller: _companyController,
              decoration: InputDecoration(
                labelText: 'Company Name',
                hintText: 'Enter company name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: Icon(
                  Icons.business_center,
                  color: Colors.green[600],
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () =>
                    _addCompany(context), // ✅ Pass context for Provider
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Add Company',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addCompany(BuildContext context) async {
    // ✅ Added async for Firestore save
    if (_companyController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter company name'),
          backgroundColor: Colors.red[400],
        ),
      );
      return;
    }

    try {
      // ✅ Save to Firestore via Provider
      final provider = Provider.of<AddCompanyProvider>(context, listen: false);
      await provider.addCompany(_companyController.text.trim());

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Company "${_companyController.text}" added successfully!',
          ),
          backgroundColor: Colors.green[600],
        ),
      );

      _companyController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error adding company: $e'),
          backgroundColor: Colors.red[400],
        ),
      );
    }
  }
}
