import 'package:equatable/equatable.dart';

enum PeerConnectionState { discovered, requesting, connected, transferring, disconnected }

class PeerDevice extends Equatable {
  final String endpointId;
  final String name;
  final String? deviceModel;
  final PeerConnectionState state;
  final DateTime discoveredAt;

  const PeerDevice({
    required this.endpointId,
    required this.name,
    this.deviceModel,
    this.state = PeerConnectionState.discovered,
    required this.discoveredAt,
  });

  PeerDevice copyWith({
    String? endpointId,
    String? name,
    String? deviceModel,
    PeerConnectionState? state,
    DateTime? discoveredAt,
  }) {
    return PeerDevice(
      endpointId: endpointId ?? this.endpointId,
      name: name ?? this.name,
      deviceModel: deviceModel ?? this.deviceModel,
      state: state ?? this.state,
      discoveredAt: discoveredAt ?? this.discoveredAt,
    );
  }

  @override
  List<Object?> get props => [endpointId, name, state];
}
