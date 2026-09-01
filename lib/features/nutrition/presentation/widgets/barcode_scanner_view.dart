import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:fitnessapp/features/nutrition/data/services/barcode_service.dart';

class BarcodeScannerView extends StatefulWidget {
  final BarcodeService service;
  final ValueChanged<String> onBarcodeDetected;

  const BarcodeScannerView({
    super.key,
    required this.service,
    required this.onBarcodeDetected,
  });

  @override
  State<BarcodeScannerView> createState() => _BarcodeScannerViewState();
}

class _BarcodeScannerViewState extends State<BarcodeScannerView> {
  late final MobileScannerController _controller;

  bool _hasDetectedBarcode = false;

  @override
  void initState() {
    super.initState();

    _controller = widget.service.createController();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasDetectedBarcode) {
      return;
    }

    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;

      if (value == null || value.isEmpty) {
        continue;
      }

      _hasDetectedBarcode = true;

      widget.onBarcodeDetected(value);

      break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MobileScanner(
      controller: _controller,
      fit: BoxFit.cover,
      onDetect: _onDetect,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
