import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeService {
  MobileScannerController createController() {
    return MobileScannerController(
      autoStart: true,
      detectionSpeed: DetectionSpeed.normal,
      formats: const [
        BarcodeFormat.ean13,
        BarcodeFormat.ean8,
        BarcodeFormat.upcA,
        BarcodeFormat.upcE,
      ],
    );
  }
}
