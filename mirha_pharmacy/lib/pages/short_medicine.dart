import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/short_medicine_model.dart';
import '../providers/short_medicine_provider.dart';

class ShortMedicine extends StatefulWidget {
  @override
  _ShortMedicineState createState() => _ShortMedicineState();
}

class _ShortMedicineState extends State<ShortMedicine> {
  final _nameController = TextEditingController();
  final _doseController = TextEditingController();
  final _infoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Provider.of<ShortMedicineProvider>(context, listen: false).fetchMedicines();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        backgroundColor: Colors.green[600],
        title: Text(
          'Short Medicine Record',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Consumer<ShortMedicineProvider>(
        builder: (context, provider, child) {
          final medicines = provider.medicines;

          return SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAddForm(provider),
                SizedBox(height: 24),
                medicines.isNotEmpty
                    ? _buildMedicinesByDate(medicines, provider)
                    : _buildEmptyState(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAddForm(ShortMedicineProvider provider) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add Medicine',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
            ),
            SizedBox(height: 16),
            _buildTextField(_nameController, 'Medicine Name', Icons.medication),
            SizedBox(height: 12),
            _buildTextField(_doseController, 'Dose', Icons.local_pharmacy),
            SizedBox(height: 12),
            _buildTextField(
              _infoController,
              'Additional Info',
              Icons.info_outline,
              maxLines: 2,
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_nameController.text.trim().isEmpty ||
                      _doseController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Please fill in medicine name and dose'),
                        backgroundColor: Colors.red[400],
                      ),
                    );
                    return;
                  }

                  provider.addMedicine(
                    ShortMedicineModel(
                      medicineName: _nameController.text.trim(),
                      medicineDose: _doseController.text.trim(),
                      additionalInfo: _infoController.text.trim(),
                      date: DateTime.now(),
                    ),
                  );

                  _nameController.clear();
                  _doseController.clear();
                  _infoController.clear();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Medicine added successfully!'),
                      backgroundColor: Colors.green[600],
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Add Medicine',
                  style: TextStyle(
                    fontSize: 16,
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

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        prefixIcon: Icon(icon, color: Colors.green[600]),
      ),
    );
  }

  Widget _buildMedicinesByDate(
    List<ShortMedicineModel> medicines,
    ShortMedicineProvider provider,
  ) {
    Map<String, List<ShortMedicineModel>> grouped = {};

    for (var med in medicines) {
      String dateKey = _formatDate(med.date);
      grouped.putIfAbsent(dateKey, () => []).add(med);
    }

    var sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sortedKeys.map((dateKey) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 8, bottom: 8),
              child: Text(
                dateKey,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.green[700],
                ),
              ),
            ),
            ...grouped[dateKey]!.map(
              (med) => _buildMedicineCard(med, provider),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildMedicineCard(
    ShortMedicineModel medicine,
    ShortMedicineProvider provider,
  ) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(Icons.medication, color: Colors.green[600]),
        title: Text(
          "${medicine.medicineName} - ${medicine.medicineDose}",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.green[800],
          ),
        ),
        subtitle: medicine.additionalInfo.isNotEmpty
            ? Text(
                medicine.additionalInfo,
                style: TextStyle(color: Colors.grey[700]),
              )
            : null,
        trailing: IconButton(
          icon: Icon(Icons.delete, color: Colors.red[400]),
          onPressed: () => provider.deleteMedicine(medicine.id),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          SizedBox(height: 40),
          Icon(Icons.medication_liquid, size: 64, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            'No medicines added yet',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(Duration(days: 1));
    final medicineDate = DateTime(date.year, date.month, date.day);

    if (medicineDate == today) {
      return 'Today';
    } else if (medicineDate == yesterday) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
