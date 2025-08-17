import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:mirha_pharmacy/firebase_options.dart';
import 'package:mirha_pharmacy/pages/splash_screen.dart';
import 'package:mirha_pharmacy/providers/add_company_provider.dart';
import 'package:mirha_pharmacy/providers/add_distributor_provider.dart';
import 'package:mirha_pharmacy/providers/add_medicine_provider.dart';
import 'package:mirha_pharmacy/providers/auth_provider.dart';
import 'package:mirha_pharmacy/providers/order_provider.dart';
import 'package:mirha_pharmacy/providers/short_medicine_provider.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AddMedicineProvider()),
        ChangeNotifierProvider(create: (_) => AddCompanyProvider()),
        ChangeNotifierProvider(create: (_) => AddDistributorProvider()),
        ChangeNotifierProvider(create: (_) => ShortMedicineProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mircha Pharmacy',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: SplashScreen(),
    );
  }
}
