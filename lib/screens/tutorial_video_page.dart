import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class TutorialVideoPage extends StatefulWidget {
  const TutorialVideoPage({super.key});

  @override
  State<TutorialVideoPage> createState() => _TutorialVideoPageState();
}

class _TutorialVideoPageState extends State<TutorialVideoPage> {
  late final VideoPlayerController _controller;
  String? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset('assets/videos/explicacao.mp4');
    _initializeVideo();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _initializeVideo() async {
    try {
      await _controller.initialize();
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Não foi possível carregar o vídeo: $error';
      });
    }
  }

  Future<void> _togglePlayback() async {
    try {
      if (_controller.value.isPlaying) {
        await _controller.pause();
      } else {
        if (_controller.value.position >= _controller.value.duration) {
          await _controller.seekTo(Duration.zero);
        }
        await _controller.play();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Não foi possível reproduzir o vídeo: $error';
      });
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text('Como usar'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Guia de uso',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Assista ao vídeo para conhecer o teleprompter.',
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: Center(
                          child: _buildVideo(constraints),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildVideo(BoxConstraints constraints) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error case final error?) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            error,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    final aspectRatio = _controller.value.aspectRatio > 0
        ? _controller.value.aspectRatio
        : 16 / 9;

    return LayoutBuilder(
      builder: (context, videoConstraints) {
        final maxWidth = videoConstraints.maxWidth;
        final maxHeight = videoConstraints.maxHeight;

        const controlsHeight = 60.0;
        final availableVideoHeight = (maxHeight - controlsHeight).clamp(
          100.0,
          double.infinity,
        );

        double width = maxWidth;
        double height = width / aspectRatio;

        if (height > availableVideoHeight) {
          height = availableVideoHeight;
          width = height * aspectRatio;
        }

        return SizedBox(
          width: width,
          height: height + controlsHeight,
          child: Column(
            children: [
              SizedBox(
                width: width,
                height: height,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: VideoPlayer(_controller),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: _controller,
                  builder: (context, value, child) {
                    return Row(
                      children: [
                        IconButton.filled(
                          tooltip: value.isPlaying
                              ? 'Pausar vídeo'
                              : 'Reproduzir vídeo',
                          onPressed: _togglePlayback,
                          icon: Icon(
                            value.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _formatDuration(value.position),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Expanded(
                          child: VideoProgressIndicator(
                            _controller,
                            allowScrubbing: true,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            colors: VideoProgressColors(
                              playedColor:
                                  Theme.of(context).colorScheme.primary,
                              bufferedColor: Colors.black26,
                              backgroundColor: Colors.black12,
                            ),
                          ),
                        ),
                        Text(
                          _formatDuration(value.duration),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
