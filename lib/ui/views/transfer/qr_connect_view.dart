import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/views/transfer/qr_connect_viewmodel.dart';

class QrConnectView extends StackedView<QrConnectViewModel> {
  const QrConnectView({super.key});

  @override
  Widget builder(
      BuildContext context, QrConnectViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => viewModel.navigationService.back(),
        ),
        title: const Text(
          'Scan QR Code',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _ScannerBody(viewModel: viewModel, theme: theme),
      ),
    );
  }

  @override
  QrConnectViewModel viewModelBuilder(BuildContext context) =>
      QrConnectViewModel();
}

class _ScannerBody extends StatefulWidget {
  final QrConnectViewModel viewModel;
  final ThemeData theme;
  const _ScannerBody({required this.viewModel, required this.theme});

  @override
  State<_ScannerBody> createState() => _ScannerBodyState();
}

class _ScannerBodyState extends State<_ScannerBody> {
  final MobileScannerController _scannerController = MobileScannerController();
  bool _hasScanned = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    _hasScanned = true;
    widget.viewModel.onQRScanned(barcode!.rawValue!);
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF4CAF50);

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              // Camera feed
              MobileScanner(
                controller: _scannerController,
                onDetect: _onDetect,
              ),
              // Scan frame overlay
              Center(
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    border: Border.all(color: accent.withValues(alpha: 0.8), width: 3),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Stack(
                    children: [
                      // Corner accents
                      ..._buildCorners(accent),
                    ],
                  ),
                ),
              ),
              // Darkened area outside the scan frame
              Center(
                child: SizedBox(
                  width: 260,
                  height: 260,
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
              ),
              // Connecting overlay
              if (widget.viewModel.isConnecting)
                Container(
                  color: Colors.black.withValues(alpha: 0.75),
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                            color: Color(0xFF4CAF50), strokeWidth: 3),
                        SizedBox(height: 24),
                        Text('Connecting...',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 18)),
                      ],
                    ),
                  ),
                ),
              // Success overlay
              if (widget.viewModel.scanSuccess)
                Container(
                  color: Colors.black.withValues(alpha: 0.75),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: const BoxDecoration(
                            color: Color(0xFF4CAF50),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check_rounded,
                              color: Colors.white, size: 48),
                        ),
                        const SizedBox(height: 24),
                        const Text('Connected!',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 20)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Bottom area
        Container(
          color: Colors.black,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.viewModel.connectionError != null) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline_rounded,
                          size: 20, color: Colors.red.shade300),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          widget.viewModel.connectionError!,
                          style: TextStyle(
                              color: Colors.red.shade300,
                              fontSize: 13,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    widget.viewModel.resetScanState();
                    setState(() => _hasScanned = false);
                  },
                  child: const Text('Try Again',
                      style: TextStyle(
                          color: Color(0xFF4CAF50),
                          fontWeight: FontWeight.w600)),
                ),
              ] else
                Text(
                  'Point the camera at the sender\'s QR code',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 14),
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildCorners(Color color) {
    const len = 30.0;
    const thickness = 4.0;

    Widget corner(Alignment alignment) {
      final isTop = alignment.y < 0;
      final isLeft = alignment.x < 0;
      return Positioned(
        top: isTop ? 0 : null,
        bottom: isTop ? null : 0,
        left: isLeft ? 0 : null,
        right: isLeft ? null : 0,
        child: SizedBox(
          width: len,
          height: len,
          child: CustomPaint(
            painter: _CornerPainter(
              color: color,
              thickness: thickness,
              topLeft: isTop && isLeft,
              topRight: isTop && !isLeft,
              bottomLeft: !isTop && isLeft,
              bottomRight: !isTop && !isLeft,
            ),
          ),
        ),
      );
    }

    return [
      corner(Alignment.topLeft),
      corner(Alignment.topRight),
      corner(Alignment.bottomLeft),
      corner(Alignment.bottomRight),
    ];
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final double thickness;
  final bool topLeft, topRight, bottomLeft, bottomRight;

  _CornerPainter({
    required this.color,
    required this.thickness,
    this.topLeft = false,
    this.topRight = false,
    this.bottomLeft = false,
    this.bottomRight = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (topLeft) {
      canvas.drawLine(Offset(0, thickness / 2), Offset(size.width, thickness / 2), paint);
      canvas.drawLine(Offset(thickness / 2, 0), Offset(thickness / 2, size.height), paint);
    } else if (topRight) {
      canvas.drawLine(Offset(0, thickness / 2), Offset(size.width, thickness / 2), paint);
      canvas.drawLine(Offset(size.width - thickness / 2, 0),
          Offset(size.width - thickness / 2, size.height), paint);
    } else if (bottomLeft) {
      canvas.drawLine(Offset(0, size.height - thickness / 2),
          Offset(size.width, size.height - thickness / 2), paint);
      canvas.drawLine(Offset(thickness / 2, 0), Offset(thickness / 2, size.height), paint);
    } else if (bottomRight) {
      canvas.drawLine(Offset(0, size.height - thickness / 2),
          Offset(size.width, size.height - thickness / 2), paint);
      canvas.drawLine(Offset(size.width - thickness / 2, 0),
          Offset(size.width - thickness / 2, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CornerPainter old) => false;
}
