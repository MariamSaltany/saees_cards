import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:saees_cards/helpers/consts.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  MobileScannerController? cameraController;
  bool isProcessing = false;
  bool torchEnabled = false;
  bool _hasPermission = false;
  bool _isPermissionLoading = true;

  @override
  void initState() {
    super.initState();
    _checkAndRequestPermission();
  }

  Future<void> _checkAndRequestPermission() async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      var status = await Permission.camera.status;
      if (!status.isGranted) {
        status = await Permission.camera.request();
      }

      if (mounted) {
        setState(() {
          _hasPermission = status.isGranted;
          _isPermissionLoading = false;
        });

        if (!_hasPermission) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Camera permission required"),
                backgroundColor: Colors.red,
                action: SnackBarAction(
                  label: "Settings",
                  textColor: Colors.white,
                  onPressed: () => openAppSettings(),
                ),
              ),
            );
          }
        } else {
          cameraController = MobileScannerController(
            detectionSpeed: DetectionSpeed.noDuplicates,
            autoStart: true,
          );
        }
      }
    });
  }

  void _handleScan(BarcodeCapture capture) {
    if (isProcessing || !mounted) return;

    final List<Barcode> barcodes = capture.barcodes;
    final String? qrValue = barcodes.isNotEmpty
        ? barcodes.first.rawValue
        : null;

    if (qrValue == null) return;

    setState(() => isProcessing = true);

    Future.delayed(Duration(milliseconds: 500), () {
      if (mounted) {
        Navigator.pop(context, qrValue);
      }
    });
  }

  Future<void> _toggleTorch() async {
    if (cameraController == null || isProcessing) return;
    try {
      await cameraController!.toggleTorch();
      if (mounted) {
        setState(() => torchEnabled = !torchEnabled);
      }
    } catch (e) {
      debugPrint("Torch error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isPermissionLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: primaryColor)),
      );
    }

    if (!_hasPermission) {
      return Scaffold(
        appBar: AppBar(
          title: Text("QR Scanner"),
          backgroundColor: primaryColor,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.camera_alt_outlined, size: 100, color: Colors.grey),
              SizedBox(height: 24),
              Text("Camera permission required", style: labelLarge),
              SizedBox(height: 16),
              Text(
                "Grant access to scan QR codes",
                style: bodyMedium.copyWith(color: Colors.grey),
              ),
              SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _checkAndRequestPermission,
                icon: Icon(Icons.camera),
                label: Text("Grant Permission"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Scan QR", style: labelMedium.copyWith(color: whiteColor)),
        backgroundColor: primaryColor,
        foregroundColor: whiteColor,
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: _handleScan,
            fit: BoxFit.cover,
          ),
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.white.withOpacity(0.9),
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "Position QR inside frame",
                  style: bodyMedium.copyWith(
                    color: whiteColor,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          if (isProcessing)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: primaryColor),
                    SizedBox(height: 16),
                    Text(
                      "Scanning...",
                      style: labelMedium.copyWith(color: whiteColor),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _toggleTorch,
        backgroundColor: Colors.white,
        elevation: 8,
        child: Icon(
          torchEnabled ? Icons.flash_on : Icons.flash_off,
          color: torchEnabled ? Colors.yellow[700]! : Colors.grey[600]!,
        ),
      ),
    );
  }

  @override
  void dispose() {
    cameraController?.dispose();
    super.dispose();
  }
}
