import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:fitnessapp/features/nutrition/data/services/barcode_service.dart';

class BarcodeScannerView extends StatefulWidget {
  final BarcodeService service;
  final ValueChanged<String> onBarcodeDetected;
  final bool isPaused;

  const BarcodeScannerView({
    super.key,
    required this.service,
    required this.onBarcodeDetected,
    this.isPaused = false,
  });

  @override
  State<BarcodeScannerView> createState() => _BarcodeScannerViewState();
}

class _BarcodeScannerViewState extends State<BarcodeScannerView> {
  late final MobileScannerController _controller;

  bool _hasDetectedBarcode = false;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();

    _controller = widget.service.createController();
  }

  @override
  void didUpdateWidget(covariant BarcodeScannerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPaused && !widget.isPaused) {
      _hasDetectedBarcode = false;
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasDetectedBarcode || widget.isPaused) {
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
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _controller,
          fit: BoxFit.cover,
          onDetect: _onDetect,
        ),
        Positioned(
          top: 12,
          right: 12,
          child: IconButton(
            onPressed: () async {
              await _controller.toggleTorch();
              if (mounted) {
                setState(() => _torchOn = !_torchOn);
              }
            },
            tooltip: _torchOn ? 'Turn flash off' : 'Turn flash on',
            style: IconButton.styleFrom(
              backgroundColor: Colors.black54,
              foregroundColor: _torchOn ? const Color(0xFFC084FC) : Colors.white,
            ),
            icon: Icon(
              _torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
