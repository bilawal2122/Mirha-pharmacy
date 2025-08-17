import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mirha_pharmacy/providers/add_distributor_provider.dart';
import 'package:mirha_pharmacy/models/add_distributor_model.dart';
import 'package:mirha_pharmacy/models/add_medicine_model.dart';

class SearchDistributorPage extends StatefulWidget {
  @override
  _SearchDistributorPageState createState() => _SearchDistributorPageState();
}

class _SearchDistributorPageState extends State<SearchDistributorPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final distributorProvider = Provider.of<AddDistributorProvider>(
      context,
      listen: false,
    );
    distributorProvider.fetchDistributors();
  }

  @override
  Widget build(BuildContext context) {
    final distributorProvider = Provider.of<AddDistributorProvider>(context);
    final distributors = distributorProvider.distributors.where((dist) {
      if (_searchQuery.isEmpty) return true;
      return dist.distributorName.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
    }).toList();

    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        backgroundColor: Colors.green[600],
        title: const Text(
          'Search Distributor',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: distributors.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: distributors.length,
                    itemBuilder: (context, index) {
                      return _buildDistributorCard(distributors[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search distributors...',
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
        onChanged: (value) {
          setState(() => _searchQuery = value);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No distributors found',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildDistributorCard(AddDistributorModel distributor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 12,
        ),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.local_shipping, color: Colors.green[600], size: 24),
        ),
        title: Text(
          distributor.distributorName,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.green,
          ),
        ),
        // trailing: Text(
        //   distributor.distributorCompany,
        //   style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        // ),
        onTap: () => _showDistributorDetails(distributor),
      ),
    );
  }

  void _showDistributorDetails(AddDistributorModel distributor) async {
    // Fetch medicines for this distributor (by name, since that's how it's stored)
    List<AddMedicineModel> medicines = await _fetchMedicinesForDistributor(
      distributor.distributorName,
    );

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Name:', distributor.distributorName),
              // _buildDetailRow('Company:', distributor.distributorCompany),
              _buildDetailRow('Phone:', distributor.distributorPhone),
              _buildDetailRow('Delivery Days:', distributor.deliveryDays),
              const SizedBox(height: 16),

              const Text(
                "Medicines:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              if (medicines.isEmpty) const Text("No medicines assigned."),
              ...medicines.map(
                (med) => ListTile(
                  title: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(
                        0.1,
                      ), // Background color with opacity
                      borderRadius: BorderRadius.circular(20), // Capsule shape
                    ),
                    child: Text(
                      "${med.medicineName} - ${med.medicineDose}", // Single line
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// FIX: Changed from distributorId to medicine_distributor (distributor name)
  Future<List<AddMedicineModel>> _fetchMedicinesForDistributor(
    String distributorName,
  ) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('medicines')
          .where('medicine_distributor', isEqualTo: distributorName)
          .get();

      return snapshot.docs.map((doc) {
        return AddMedicineModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    } catch (e) {
      debugPrint("Error fetching medicines: $e");
      return [];
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }
}
