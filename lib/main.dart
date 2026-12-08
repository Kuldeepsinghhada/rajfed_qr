import 'dart:io' show SecurityContext, TlsException;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:rajfed_qr/APIService/shared_preference_helper.dart';
import 'package:rajfed_qr/Screens/Incharge/incharge_dashboard/incharge_dashboard_screen.dart';
import 'package:rajfed_qr/Screens/Operator/OperatorDashboard/operator_dashboard.dart';
import 'package:rajfed_qr/Screens/Warehouse/warehouse_dashboard.dart';
import 'package:rajfed_qr/Screens/Warehouse/warehouse_manager_screen.dart';
import 'package:upgrader/upgrader.dart';
import 'Screens/Admin/admin_home_screen.dart';
import 'package:rajfed_qr/AadhaarAuth/aadhaar_auth_screen.dart';
import 'package:rajfed_qr/Screens/Registration/screens/information_page.dart';
import 'package:rajfed_qr/Screens/Registration/screens/jan_aadhar_page.dart';
import 'package:rajfed_qr/Screens/Registration/screens/farmer_detail_page.dart';
import 'package:rajfed_qr/Screens/Registration/screens/bataidar_page.dart';
import 'Screens/OpenSource/farmer_desk_screen/farmer_desk_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Loads DigiCert TLS RSA4096 Root G5 into [SecurityContext.defaultContext]
/// so Android 13 and older devices trust certificates chained to the G5 root.
Future<void> _loadBundledRootCerts() async {
  if (kIsWeb) return;
  try {
    final certData = await rootBundle.load(
      'assets/certs/digicert_tls_rsa4096_root_g5.pem',
    );
    SecurityContext.defaultContext.setTrustedCertificatesBytes(
      certData.buffer.asUint8List(
        certData.offsetInBytes,
        certData.lengthInBytes,
      ),
    );
  } on TlsException catch (e) {
    final msg = e.osError?.message ?? e.message;
    if (!msg.contains('CERT_ALREADY_IN_HASH_TABLE')) {
      debugPrint('TLS root cert load warning: $e');
    }
  } catch (e) {
    debugPrint('Failed to load bundled root cert: $e');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _loadBundledRootCerts();

  // App default initial route should be FarmerDeskScreen
  Widget initialRoute = FarmerDeskScreen();

  // Ensure token is loaded (value not used here). If you plan to use it later, restore assignment.
  await SharedPreferenceHelper.instance.getToken();
  var userType = await SharedPreferenceHelper.instance.getUserType();

  if (userType == 10) {
    initialRoute = OperatorDashboard();
  } else if (userType == 2) {
    initialRoute = InchargeDashboard();
  } else if (userType == 13) {
    initialRoute = WareHouseDashboard();
  } else if (userType == 8) {
    initialRoute = const WarehouseManagerScreen();
  } else if (userType == 7) {
    initialRoute = AdminHomeScreen();
  }

  runApp(MyApp(initialRoute: initialRoute));
}

class MyApp extends StatelessWidget {
  final Widget? initialRoute;

  const MyApp({super.key, this.initialRoute});

  @override
  Widget build(BuildContext context) {
    // Seed color used throughout the theme
    const seedColor = Color(0xFFB7D77A);

    return MaterialApp(
      title: 'Rajfed Kishan',
      navigatorKey: navigatorKey,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
        primaryColor: seedColor,
        // App bar styling
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFB7D77A),
          foregroundColor: Colors.black,
          centerTitle: true,
          elevation: 0,
          surfaceTintColor: Colors.transparent, // ⭐ IMPORTANT
        ),
        // Unified input decoration theme so all textfields/dropdowns align visually
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey.shade100,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.0),
            borderSide: BorderSide(color: Colors.grey.shade400, width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.0),
            borderSide: BorderSide(color: seedColor, width: 1.5),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          ),
        ),
      ),
      // Register the information page route so it can be opened by name
      routes: {
        InformationPage.routeName: (ctx) => const InformationPage(),
        JanAadharPage.routeName: (ctx) => const JanAadharPage(),
        FarmerDetailPage.routeName: (ctx) => const FarmerDetailPage(),
        BataidarPage.routeName: (ctx) => const BataidarPage(),
        AadhaarAuthScreen.routeName: (ctx) => const AadhaarAuthScreen(),
      },
      home: UpgradeAlert(
        upgrader: Upgrader(durationUntilAlertAgain: Duration.zero),
        child: initialRoute!,
      ),
    );
  }
}
