import 'dart:math' as math;

import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/components/tween_animation_wrapper.dart';
import 'package:fileshare/ui/common/model/peer_device_model.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/views/transfer/device_discovery_viewmodel.dart';
import 'package:fileshare/ui/views/transfer/qr_connect_view.dart';

class DeviceDiscoveryView extends StackedView<DeviceDiscoveryViewModel> {
  final DiscoveryMode mode;
  const DeviceDiscoveryView({super.key, required this.mode});

  @override
  Widget builder(
      BuildContext context, DeviceDiscoveryViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      appBar: _buildAppBar(context, viewModel, theme),
      body: SafeArea(
        child: !viewModel.permissionChecked
            ? const Center(child: CircularProgressIndicator())
            : !viewModel.hasPermission
                ? _buildPermissionScreen(context, viewModel, theme)
                : viewModel.mode == DiscoveryMode.send
                    ? _buildSendContent(context, viewModel, theme)
                    : _buildReceiveContent(context, viewModel, theme),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context, DeviceDiscoveryViewModel viewModel, ThemeData theme) {
    final isSend = viewModel.mode == DiscoveryMode.send;
    final color = isSend ? theme.colorScheme.primary : const Color(0xFF4CAF50);

    return AppBar(
      backgroundColor: adaptiveBackground(context),
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new_rounded, color: theme.iconTheme.color),
        onPressed: () => viewModel.navigationService.back(),
      ),
      title: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isSend ? Icons.upload_rounded : Icons.download_rounded,
                size: 16, color: color),
            const SizedBox(width: 5),
            Text(
              isSend ? 'Sending' : 'Receiving',
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildPermissionScreen(
      BuildContext context, DeviceDiscoveryViewModel viewModel, ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.wifi_tethering_off_rounded,
                  size: 64, color: Colors.orange),
            ),
            const SizedBox(height: 24),
            Text('Permissions Required',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(
              'FileShare needs Location, Wi-Fi, and Bluetooth permissions '
              'to discover nearby devices.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.hintColor, height: 1.5),
            ),
            const SizedBox(height: 32),
            AdaptiveNeuButton(
              onPressed: viewModel.retryPermissions,
              style: NeumorphicStyle(
                depth: 4,
                intensity: 0.65,
                color: theme.colorScheme.primary,
                boxShape:
                    NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              child: const Text('Grant Permissions',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15)),
            ),
          ],
        ),
      ),
    );
  }

  // ─── SEND MODE: Just my QR code, clean and simple ─────────────────────────

  Widget _buildSendContent(
      BuildContext context, DeviceDiscoveryViewModel viewModel, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final accent = theme.colorScheme.primary;

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            TweenAnimatedWrapper(
              delay: const Duration(milliseconds: 100),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.qr_code_2_rounded,
                    size: 40, color: accent),
              ),
            ),
            const SizedBox(height: 20),
            TweenAnimatedWrapper(
              delay: const Duration(milliseconds: 150),
              child: Text('Share this QR code',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            TweenAnimatedWrapper(
              delay: const Duration(milliseconds: 200),
              child: Text(
                'Ask the receiver to scan this code',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.hintColor),
              ),
            ),
            const SizedBox(height: 36),
            TweenAnimatedWrapper(
              delay: const Duration(milliseconds: 300),
              child: AdaptiveNeu(
                style: NeumorphicStyle(
                  depth: 8,
                  intensity: 0.65,
                  boxShape:
                      NeumorphicBoxShape.roundRect(BorderRadius.circular(28)),
                ),
                padding: const EdgeInsets.all(32),
                child: QrImageView(
                  data: viewModel.qrPayload,
                  version: QrVersions.auto,
                  size: 240,
                  eyeStyle: QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  dataModuleStyle: QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.circle,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  backgroundColor: isDark ? Colors.grey.shade900 : Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 28),
            TweenAnimatedWrapper(
              delay: const Duration(milliseconds: 400),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.phone_android_rounded,
                        size: 18, color: accent),
                    const SizedBox(width: 8),
                    Text(
                      viewModel.deviceName,
                      style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700, color: accent),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TweenAnimatedWrapper(
              delay: const Duration(milliseconds: 450),
              child: Text(
                'Waiting for receiver to connect...',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.hintColor),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ─── RECEIVE MODE: Radar with peer cards inside + Scan QR button ──────────

  Widget _buildReceiveContent(
      BuildContext context, DeviceDiscoveryViewModel viewModel, ThemeData theme) {
    return Stack(
      children: [
        Column(
          children: [
            const SizedBox(height: 8),
            Expanded(
              child: _LiveRadar(
                isScanning: viewModel.isScanning,
                peers: viewModel.allPeers,
                onPeerTap: (peer) {
                  if (peer.state == PeerConnectionState.connected) {
                    // Already connected — no action needed on receiver
                  } else {
                    viewModel.connectToPeer(peer.endpointId);
                  }
                },
              ),
            ),
            const SizedBox(height: 12),
            TweenAnimatedWrapper(
              delay: const Duration(milliseconds: 100),
              child: Text(
                viewModel.isScanning
                    ? 'Searching for nearby senders...'
                    : 'Tap to search again',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.hintColor),
              ),
            ),
            const SizedBox(height: 16),
            // Scan QR button
            TweenAnimatedWrapper(
              delay: const Duration(milliseconds: 200),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: AdaptiveNeuButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const QrConnectView()),
                    );
                  },
                  style: NeumorphicStyle(
                    depth: 5,
                    intensity: 0.65,
                    color: const Color(0xFF4CAF50),
                    boxShape:
                        NeumorphicBoxShape.roundRect(BorderRadius.circular(16)),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.qr_code_scanner_rounded,
                          color: Colors.white, size: 22),
                      SizedBox(width: 10),
                      Text('Scan QR Code',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15)),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 24),
          ],
        ),
        if (viewModel.pendingRequest != null)
          _ConnectionRequestOverlay(
            peer: viewModel.pendingRequest!,
            onAccept: viewModel.acceptConnection,
            onReject: viewModel.rejectConnection,
          ),
      ],
    );
  }

  @override
  DeviceDiscoveryViewModel viewModelBuilder(BuildContext context) =>
      DeviceDiscoveryViewModel();

  @override
  void onViewModelReady(DeviceDiscoveryViewModel viewModel) =>
      viewModel.init(mode);
}

// ─── Live Radar with peer cards inside ──────────────────────────────────────

class _LiveRadar extends StatefulWidget {
  final bool isScanning;
  final List<PeerDevice> peers;
  final ValueChanged<PeerDevice> onPeerTap;

  const _LiveRadar({
    required this.isScanning,
    required this.peers,
    required this.onPeerTap,
  });

  @override
  State<_LiveRadar> createState() => _LiveRadarState();
}

class _LiveRadarState extends State<_LiveRadar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Map<String, _PeerPlacement> _placements = {};
  final _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    if (widget.isScanning) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant _LiveRadar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isScanning && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isScanning && _controller.isAnimating) {
      _controller.stop();
    }
    _updatePlacements();
  }

  void _updatePlacements() {
    for (final peer in widget.peers) {
      if (!_placements.containsKey(peer.endpointId)) {
        // Place at a random angle and distance within the radar
        final angle = _rng.nextDouble() * 2 * math.pi;
        final dist = 0.35 + _rng.nextDouble() * 0.5; // 35%–85% of radius
        _placements[peer.endpointId] = _PeerPlacement(angle: angle, dist: dist);
      }
    }
    final activeIds = widget.peers.map((p) => p.endpointId).toSet();
    _placements.removeWhere((k, _) => !activeIds.contains(k));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const accent = Color(0xFF4CAF50);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth, constraints.maxHeight);
        final radarSize = size * 0.9;
        final center = Offset(radarSize / 2, radarSize / 2);
        final maxRadius = radarSize / 2;

        return Center(
          child: SizedBox(
            width: radarSize,
            height: radarSize,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Radar background
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _RadarPainter(
                          progress: _controller.value,
                          color: accent,
                          isScanning: widget.isScanning,
                        ),
                      ),
                    ),
                    // Center device icon
                    Positioned(
                      left: center.dx - 30,
                      top: center.dy - 30,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: accent.withValues(alpha: 0.3), width: 2),
                        ),
                        child: const Icon(Icons.phone_android_rounded,
                            color: accent, size: 28),
                      ),
                    ),
                    // Peer cards inside the radar
                    for (final peer in widget.peers)
                      if (_placements.containsKey(peer.endpointId))
                        _buildPeerCard(
                            context, peer, center, maxRadius, theme, accent),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildPeerCard(BuildContext context, PeerDevice peer, Offset center,
      double maxRadius, ThemeData theme, Color accent) {
    final placement = _placements[peer.endpointId]!;
    final dx = center.dx + math.cos(placement.angle) * maxRadius * placement.dist;
    final dy = center.dy + math.sin(placement.angle) * maxRadius * placement.dist;
    final isConnected = peer.state == PeerConnectionState.connected;
    final isRequesting = peer.state == PeerConnectionState.requesting;

    const cardWidth = 110.0;
    const cardHeight = 56.0;

    return Positioned(
      left: dx - cardWidth / 2,
      top: dy - cardHeight / 2,
      child: GestureDetector(
        onTap: () => widget.onPeerTap(peer),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: cardWidth,
          height: cardHeight,
          decoration: BoxDecoration(
            color: isConnected
                ? accent.withValues(alpha: 0.15)
                : (theme.brightness == Brightness.dark
                    ? Colors.grey.shade800
                    : Colors.white),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isConnected
                  ? accent.withValues(alpha: 0.6)
                  : accent.withValues(alpha: 0.25),
              width: isConnected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: isConnected ? 0.3 : 0.12),
                blurRadius: isConnected ? 12 : 6,
                spreadRadius: isConnected ? 2 : 0,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isConnected
                          ? accent
                          : isRequesting
                              ? Colors.orange
                              : accent.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      peer.name,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isConnected
                            ? accent
                            : theme.textTheme.bodyMedium?.color,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                isConnected
                    ? 'Connected'
                    : isRequesting
                        ? 'Connecting...'
                        : 'Tap to connect',
                style: TextStyle(
                  fontSize: 9,
                  color: isConnected ? accent : theme.hintColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PeerPlacement {
  final double angle;
  final double dist;
  const _PeerPlacement({required this.angle, required this.dist});
}

// ─── Radar Painter ──────────────────────────────────────────────────────────

class _RadarPainter extends CustomPainter {
  final double progress;
  final Color color;
  final bool isScanning;

  _RadarPainter({
    required this.progress,
    required this.color,
    required this.isScanning,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) / 2;

    // Static concentric rings
    for (var i = 1; i <= 4; i++) {
      final radius = maxRadius * (i / 4);
      final paint = Paint()
        ..color = color.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawCircle(center, radius, paint);
    }

    // Cross-hair lines
    final crossPaint = Paint()
      ..color = color.withValues(alpha: 0.05)
      ..strokeWidth = 0.5;
    canvas.drawLine(Offset(center.dx, 0), Offset(center.dx, size.height), crossPaint);
    canvas.drawLine(Offset(0, center.dy), Offset(size.width, center.dy), crossPaint);

    // Outer ring border
    final borderPaint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, maxRadius, borderPaint);

    if (!isScanning) return;

    // Sweeping beam (like real radar)
    final sweepAngle = progress * 2 * math.pi;
    final sweepPath = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: maxRadius),
        sweepAngle - 0.6,
        0.6,
        false,
      )
      ..close();
    final sweepPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.5,
        colors: [
          color.withValues(alpha: 0.25),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius));
    canvas.drawPath(sweepPath, sweepPaint);

    // Bright leading edge
    final edgeX = center.dx + math.cos(sweepAngle) * maxRadius;
    final edgeY = center.dy + math.sin(sweepAngle) * maxRadius;
    final edgePaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(center, Offset(edgeX, edgeY), edgePaint);

    // Expanding pulse rings
    for (var i = 0; i < 2; i++) {
      final offset = (progress + i * 0.5) % 1.0;
      final radius = maxRadius * offset;
      final opacity = (1.0 - offset) * 0.2;
      final pulsePaint = Paint()
        ..color = color.withValues(alpha: opacity.clamp(0.0, 0.2))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(center, radius, pulsePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) =>
      old.progress != progress || old.isScanning != isScanning;
}

// ─── Connection Request Overlay ─────────────────────────────────────────────

class _ConnectionRequestOverlay extends StatelessWidget {
  final PeerDevice peer;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _ConnectionRequestOverlay({
    required this.peer,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: Colors.black54,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: AdaptiveNeu(
            style: NeumorphicStyle(
              depth: 6,
              intensity: 0.7,
              boxShape:
                  NeumorphicBoxShape.roundRect(BorderRadius.circular(24)),
            ),
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.wifi_tethering_rounded,
                      color: theme.colorScheme.primary, size: 36),
                ),
                const SizedBox(height: 20),
                Text('Connection Request',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('"${peer.name}" wants to connect',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.hintColor)),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: AdaptiveNeuButton(
                        onPressed: onReject,
                        style: NeumorphicStyle(
                          depth: 3,
                          boxShape: NeumorphicBoxShape.roundRect(
                              BorderRadius.circular(12)),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: Text('Decline',
                              style: TextStyle(
                                  color: Colors.red.shade400,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AdaptiveNeuButton(
                        onPressed: onAccept,
                        style: NeumorphicStyle(
                          depth: 3,
                          color: theme.colorScheme.primary,
                          boxShape: NeumorphicBoxShape.roundRect(
                              BorderRadius.circular(12)),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: const Center(
                          child: Text('Accept',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
