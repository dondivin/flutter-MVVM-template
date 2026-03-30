import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:fileshare/ui/common/model/peer_device_model.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';

class PeerDeviceCard extends StatelessWidget {
  final PeerDevice peer;
  final VoidCallback? onConnect;
  final VoidCallback? onDisconnect;

  const PeerDeviceCard({
    super.key,
    required this.peer,
    this.onConnect,
    this.onDisconnect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isConnected = peer.state == PeerConnectionState.connected ||
        peer.state == PeerConnectionState.transferring;

    return AdaptiveNeu(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _deviceAvatar(theme),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  peer.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _statusDot(theme),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _stateLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _stateColor(theme),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (peer.deviceModel != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        peer.deviceModel!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _actionButton(context, theme, isConnected),
        ],
      ),
    );
  }

  Widget _deviceAvatar(ThemeData theme) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.smartphone_rounded,
        color: theme.colorScheme.primary,
        size: 24,
      ),
    );
  }

  Widget _statusDot(ThemeData theme) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: _stateColor(theme),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _actionButton(BuildContext context, ThemeData theme, bool isConnected) {
    if (peer.state == PeerConnectionState.requesting) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    if (isConnected) {
      return AdaptiveNeuButton(
        onPressed: onDisconnect,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        style: NeumorphicStyle(
          depth: 2,
          intensity: 0.5,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(8)),
        ),
        child: Text(
          'Disconnect',
          style: TextStyle(
            color: Colors.red.shade600,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      );
    }

    return AdaptiveNeuButton(
      onPressed: onConnect,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      style: NeumorphicStyle(
        depth: 3,
        intensity: 0.6,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(8)),
        color: theme.colorScheme.primary,
      ),
      child: const Text(
        'Connect',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  String get _stateLabel {
    switch (peer.state) {
      case PeerConnectionState.discovered:
        return 'Discovered';
      case PeerConnectionState.requesting:
        return 'Connecting...';
      case PeerConnectionState.connected:
        return 'Connected';
      case PeerConnectionState.transferring:
        return 'Transferring';
      case PeerConnectionState.disconnected:
        return 'Disconnected';
    }
  }

  Color _stateColor(ThemeData theme) {
    switch (peer.state) {
      case PeerConnectionState.discovered:
        return Colors.amber;
      case PeerConnectionState.requesting:
        return Colors.orange;
      case PeerConnectionState.connected:
        return Colors.green;
      case PeerConnectionState.transferring:
        return Colors.blue;
      case PeerConnectionState.disconnected:
        return theme.hintColor;
    }
  }
}
