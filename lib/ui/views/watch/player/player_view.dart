import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:template_project/ui/common/components/stream_player.dart';

class PlayerView extends StatefulWidget {
  final String url;
  final String title;
  final bool isLive;

  const PlayerView({
    super.key,
    required this.url,
    required this.title,
    this.isLive = false,
  });

  static Future<void> open(
    BuildContext context, {
    required String url,
    required String title,
    bool isLive = false,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlayerView(url: url, title: title, isLive: isLive),
      ),
    );
  }

  @override
  State<PlayerView> createState() => _PlayerViewState();
}

class _PlayerViewState extends State<PlayerView> {
  final _playerKey = GlobalKey<StreamPlayerState>();

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Stack(
          children: [
            Center(
              child: StreamPlayer(
                key: _playerKey,
                url: widget.url,
                title: widget.title,
                isLive: widget.isLive,
                showFullscreenButton: true,
                onFullscreenToggle: () {
                  Navigator.of(context).pop();
                },
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 8,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_ios_new,
                    color: Colors.white, size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
