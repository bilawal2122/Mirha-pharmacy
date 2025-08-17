import 'package:flutter/material.dart';
import 'package:mirha_pharmacy/pages/Auth/login_screen.dart';
// import 'package:firebase_auth/firebase_auth.dart';
import 'package:mirha_pharmacy/pages/add_company_page.dart';
import 'package:mirha_pharmacy/pages/add_distributor_page.dart';
import 'package:mirha_pharmacy/pages/add_medicine_page.dart';
import 'package:mirha_pharmacy/pages/order_page.dart';
import 'package:mirha_pharmacy/pages/search_medicine_page.dart';
import 'package:mirha_pharmacy/pages/short_medicine.dart';
import 'package:mirha_pharmacy/pages/search_distributor_page.dart';
import 'package:mirha_pharmacy/providers/auth_provider.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  // Pages for the bottom navigation
  final List<Widget> _pages = [
    _HomeContent(), // main home content
    SearchMedicinePage(),
    SearchDistributorPage(),
    OrderPage(),
  ];

  void _onNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],

      appBar: AppBar(
        backgroundColor: Colors.green[600],
        elevation: 0,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_hospital, color: Colors.white, size: 28),
            SizedBox(width: 8),
            Text(
              'Mirha Pharmacy',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),

      // Drawer
     drawer: Drawer(
  backgroundColor: Colors.green[50],
  child: Column(
    children: [
      DrawerHeader(
        decoration: BoxDecoration(color: Colors.green[600]),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.local_pharmacy, size: 50, color: Colors.white),
              SizedBox(height: 8),
              Text(
                "Mirha Pharmacy",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
      ListTile(
        leading: Icon(Icons.shopping_cart, color: Colors.green[800]),
        title: Text("Order Page"),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => OrderPage()),
          );
        },
      ),
      ListTile(
        leading: Icon(Icons.report, color: Colors.green[800]),
        title: Text("Short Medicine"),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ShortMedicine()),
          );
        },
      ),
      Spacer(),
      Divider(),
      ListTile(
        leading: Icon(Icons.logout, color: Colors.red),
        title: Text("Sign Out"),
        onTap: () async {
          await Provider.of<AuthProvider>(context, listen: false).logoutUser();
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => LoginScreen()),
          );
        },
      ),
    ],
  ),
),
// Body changes dynamically based on bottom navigation
      body: IndexedStack(index: _selectedIndex, children: _pages),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.medication),
            label: "Medicine",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping),
            label: "Distributor",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: "Orders",
          ),
        ],
        selectedItemColor: Colors.white,
        unselectedItemColor: const Color.fromARGB(255, 184, 183, 183),
        backgroundColor: Colors.green[600],
      ),
    );
  }
}

/// This is the Home Page body content (cards)
class _HomeContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildOptionCard(
              icon: Icons.medication,
              title: 'Add Medicine',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => AddMedicinePage()),
                );
              },
            ),
            SizedBox(height: 20),
            _buildOptionCard(
              icon: Icons.business,
              title: 'Add Company',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => AddCompanyPage()),
                );
              },
            ),
            SizedBox(height: 20),
            _buildOptionCard(
              icon: Icons.local_shipping,
              title: 'Add Distributor',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => AddDistributorPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildOptionCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(icon, size: 48, color: Colors.green[600]),
              SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.green[800],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
