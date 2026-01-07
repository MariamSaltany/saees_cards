import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:saees_cards/helpers/consts.dart';
import 'package:saees_cards/helpers/functions_helper.dart';
import 'package:saees_cards/providers/auth_provider.dart';
import 'package:saees_cards/screens/main_screens/tabs_content/invoices_content.dart';
import 'package:saees_cards/screens/main_screens/tabs_content/wallet_content.dart';
import 'package:saees_cards/screens/qr_screens/qr_scanner.dart';
import 'package:saees_cards/widgets/dialogs/custom_drawer.dart'; // ✅ FIXED: saees_cards

class TabsScreen extends StatefulWidget {
  const TabsScreen({super.key});

  @override
  State<TabsScreen> createState() => _TabsScreenState();
}

class _TabsScreenState extends State<TabsScreen> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authConsumer, _) {
        return Scaffold(
          drawer: CustomDrawer(),
          appBar: AppBar(
            centerTitle: true,
            title: Image.asset(
              "assets/logoOnly.png",
              width: getSize(context).width * 0.2,
            ),
          ),
          body: AnimatedSwitcher(
            duration: 300.ms,
            child: currentIndex == 0 ? WalletContent() : InvoicesContent(),
          ),
          bottomNavigationBar: BottomNavigationBar(
            selectedItemColor: primaryColor,
            unselectedItemColor: Colors.grey,
            selectedLabelStyle: labelSmall.copyWith(color: primaryColor),
            unselectedLabelStyle: labelSmall.copyWith(color: Colors.grey),
            currentIndex: currentIndex,
            onTap: (value) {
              setState(() {
                currentIndex = value;
              });
            },
            items: [
              BottomNavigationBarItem(
                label: "Wallet",
                icon: Icon(Icons.wallet),
              ),
              BottomNavigationBarItem(
                label: "Invoices",
                icon: Icon(Icons.receipt),
              ),
            ],
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          floatingActionButton: FloatingActionButton(
            backgroundColor: primaryColor,
            heroTag: "qr_scanner",
            child: Icon(Icons.qr_code_scanner, color: whiteColor, size: 28),
            onPressed: () async {
              // ✅ QR FUNCTIONALITY IMPLEMENTED - Returns raw string
              final String? qrValue = await Navigator.push<String>(
                context,
                MaterialPageRoute(
                  builder: (context) => QRScannerScreen(),
                  fullscreenDialog: true,
                ),
              );

              if (qrValue != null && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("the Qcode: $qrValue"),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 3),
                    behavior: SnackBarBehavior.floating,
                  ),
                );

                print(" QR srting:$qrValue");
                setState(() => currentIndex = 0);
              }
            },
          ),
        );
      },
    );
  }
}
