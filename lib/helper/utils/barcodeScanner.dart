import 'dart:ui';

import 'package:ai_barcode_scanner/ai_barcode_scanner.dart';
import 'package:project/helper/utils/generalImports.dart';

class BarCodeScanner extends StatefulWidget {
  const BarCodeScanner({super.key});

  @override
  State<BarCodeScanner> createState() => _QrCodeScannerState();
}

class _QrCodeScannerState extends State<BarCodeScanner>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {

  late MobileScannerController controller;
  ValueNotifier<String?> lastScannedErrorBarcode = ValueNotifier(null);

  late AnimationController animationController;

  bool isFirstTimeError = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    controller = MobileScannerController(autoStart: true);

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    animationController.dispose();
    lastScannedErrorBarcode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [

          /// CAMERA
          MobileScanner(
            controller: controller,

            /// ✅ CORRECT SIGNATURE
            errorBuilder: (context, error) {
              if (isFirstTimeError) {
                isFirstTimeError = false;
                Future.delayed(const Duration(seconds: 1), () {
                  openAppSettings();
                });
              }

              return const Center(
                child: Text(
                  "Unable to open camera",
                  style: TextStyle(color: Colors.white),
                ),
              );
            },

            onDetect: (barcode) async {
              await HapticFeedback.vibrate();
              Navigator.pop(context, barcode.barcodes.first.rawValue);
            },
          ),

          /// OVERLAY
          ValueListenableBuilder(
            valueListenable: lastScannedErrorBarcode,
            builder: (_, value, __) {
              return Stack(
                children: [

                  Container(
                    decoration: ShapeDecoration(
                      shape: OverlayShape(
                        borderColor:
                        value != null ? Colors.red : Colors.white,
                        borderRadius: 16,
                        borderLength: 30,
                        borderWidth: 4,
                        cutOutWidth: 300,
                        cutOutHeight: 300,
                        overlayColor: const Color.fromRGBO(0, 0, 0, 0.7),
                      ),
                    ),
                  ),

                  /// SCAN LINE
                  AnimatedBuilder(
                    animation: animationController,
                    builder: (_, __) {
                      return Center(
                        child: Container(
                          width: 300,
                          height: 300,
                          alignment: Alignment.topCenter,
                          child: Transform.translate(
                            offset: Offset(
                              0,
                              lerpDouble(
                                  0, 290, animationController.value)!,
                            ),
                            child: Container(
                              height: 4,
                              width: 300,
                              color: ColorsRes.appColor,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class OverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderWidth;
  final double borderRadius;
  final double borderLength;
  final double cutOutWidth;
  final double cutOutHeight;
  final Color overlayColor;

  OverlayShape({
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadius,
    required this.borderLength,
    required this.cutOutWidth,
    required this.cutOutHeight,
    required this.overlayColor,
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRect(rect);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    final center = rect.center;
    final cutOutRect = Rect.fromCenter(
      center: center,
      width: cutOutWidth,
      height: cutOutHeight,
    );

    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(rect)
      ..addRRect(RRect.fromRectAndRadius(
        cutOutRect,
        Radius.circular(borderRadius),
      ));
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final paint = Paint()
      ..color = overlayColor
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..strokeWidth = borderWidth
      ..style = PaintingStyle.stroke;

    final cutOutRect = Rect.fromCenter(
      center: rect.center,
      width: cutOutWidth,
      height: cutOutHeight,
    );

    // Dark overlay
    canvas.drawPath(getInnerPath(rect), paint);

    // Border
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        cutOutRect,
        Radius.circular(borderRadius),
      ),
      borderPaint,
    );
  }

  @override
  ShapeBorder scale(double t) => this;
}

