import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class PreWorkoutVideosPage extends StatelessWidget {
  const PreWorkoutVideosPage({super.key});

  final List<Map<String, String>> videos = const [
    {
      "title": "Cardio Warm-up",
      "thumbnail": "https://img.youtube.com/vi/f3zOrYCwquE/0.jpg",
      "url": "https://youtu.be/f3zOrYCwquE",
    },
    {
      "title": "Dynamic Stretching",
      "thumbnail": "lib/images/preworkout.jpg",
      "url": "https://youtu.be/OcPs3x1vX1A?si=IdBLzQpMURomFVDn",
    },
    {
      "title": "Mobility Drill",
      "thumbnail": "lib/images/preworkout2.jpg",
      "url": "https://youtu.be/LCyP3F7gRC4?si=kldZgJ-MGcIvJirY",
    },
    {
      "title": "Activation Exercises",
      "thumbnail": "lib/images/preworkout3.jpg",
      "url": "https://youtu.be/cmple9fw65w?si=ED8LWRQEDe4ZjTvw",
    },
    {
      "title": "Workout-Specific Movements",
      "thumbnail": "lib/images/preworkout4.jpg",
      "url": "https://youtu.be/VecbXgWY0DI?si=ldzkGKsskMgouLjM",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pre-Workout Videos"),
        backgroundColor: Colors.deepPurpleAccent,
        foregroundColor: Colors.white,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: videos.length,
        itemBuilder: (context, index) {
          final video = videos[index];
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            elevation: 4,
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(15),
                    ),
                    child: VideoThumbnail(
                      thumbnailUrl: video['thumbnail']!,
                      videoUrl: video['url']!,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    video['title']!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurpleAccent,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class VideoThumbnail extends StatelessWidget {
  final String thumbnailUrl;
  final String videoUrl;

  const VideoThumbnail({
    super.key,
    required this.thumbnailUrl,
    required this.videoUrl,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FullScreenVideoPlayer(videoUrl: videoUrl),
          ),
        );
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          thumbnailUrl.startsWith("http")
              ? Image.network(
                thumbnailUrl,
                fit: BoxFit.cover,
                width: double.infinity,
              )
              : Image.asset(
                thumbnailUrl,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
          Container(
            color: Colors.black26,
            child: const Icon(Icons.play_circle, size: 64, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class FullScreenVideoPlayer extends StatefulWidget {
  final String videoUrl;

  const FullScreenVideoPlayer({super.key, required this.videoUrl});

  @override
  State<FullScreenVideoPlayer> createState() => _FullScreenVideoPlayerState();
}

class _FullScreenVideoPlayerState extends State<FullScreenVideoPlayer> {
  VideoPlayerController? _videoController;
  YoutubePlayerController? _youtubeController;
  bool _isYoutube = false;

  @override
  void initState() {
    super.initState();

    // ✅ Detect YouTube links
    if (widget.videoUrl.contains("youtube.com") ||
        widget.videoUrl.contains("youtu.be")) {
      final videoId = _extractYoutubeId(widget.videoUrl);
      if (videoId != null) {
        _isYoutube = true;
        _youtubeController = YoutubePlayerController.fromVideoId(
          videoId: videoId,
          autoPlay: true,
          params: const YoutubePlayerParams(showFullscreenButton: true),
        );
      }
    } else {
      // ✅ Normal MP4 video
      _videoController = VideoPlayerController.network(widget.videoUrl)
        ..initialize().then((_) {
          setState(() {});
          _videoController!.play();
        });
    }
  }

  String? _extractYoutubeId(String url) {
    final regExp = RegExp(
      r"(?:v=|\/)([0-9A-Za-z_-]{11}).*",
      caseSensitive: false,
    );
    final match = regExp.firstMatch(url);
    return match != null ? match.group(1) : null;
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _youtubeController?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child:
            _isYoutube
                ? YoutubePlayerScaffold(
                  controller: _youtubeController!,
                  builder:
                      (context, player) =>
                          AspectRatio(aspectRatio: 16 / 9, child: player),
                )
                : _videoController != null &&
                    _videoController!.value.isInitialized
                ? AspectRatio(
                  aspectRatio: _videoController!.value.aspectRatio,
                  child: VideoPlayer(_videoController!),
                )
                : const CircularProgressIndicator(color: Colors.white),
      ),
      floatingActionButton:
          !_isYoutube && _videoController != null
              ? FloatingActionButton(
                backgroundColor: Colors.deepPurpleAccent,
                onPressed: () {
                  setState(() {
                    _videoController!.value.isPlaying
                        ? _videoController!.pause()
                        : _videoController!.play();
                  });
                },
                child: Icon(
                  _videoController!.value.isPlaying
                      ? Icons.pause
                      : Icons.play_arrow,
                  color: Colors.white,
                ),
              )
              : null,
    );
  }
}
