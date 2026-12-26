import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import '../utils/video_loader.dart';

class VideoTrimPage extends StatefulWidget {
  const VideoTrimPage({super.key, required this.videoPath});

  final String videoPath;

  @override
  State<VideoTrimPage> createState() => _VideoTrimPageState();
}

class _VideoTrimPageState extends State<VideoTrimPage> {
  late final VideoPlayerController _controller;
  bool _isLoading = true;
  String? _error;

  Duration _trimStart = Duration.zero;
  Duration _trimEnd = Duration.zero;
  Duration _currentPosition = Duration.zero;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _controller = createVideoPlayerController(widget.videoPath);
    _initializeVideo();
  }

  @override
  void dispose() {
    _controller.removeListener(_videoListener);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _initializeVideo() async {
    try {
      await _controller.initialize();
      final duration = _controller.value.duration;
      _trimEnd = duration;
      _controller.addListener(_videoListener);
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Não foi possível carregar o vídeo gravado: $error';
      });
    }
  }

  void _videoListener() {
    if (!mounted) return;
    final position = _controller.value.position;
    setState(() {
      _currentPosition = position;
      _isPlaying = _controller.value.isPlaying;
    });

    if (_controller.value.isPlaying && position >= _trimEnd) {
      _controller.seekTo(_trimStart);
    }
  }

  Future<void> _togglePlayPause() async {
    if (_controller.value.isPlaying) {
      await _controller.pause();
    } else {
      if (_currentPosition < _trimStart || _currentPosition >= _trimEnd) {
        await _controller.seekTo(_trimStart);
      }
      await _controller.play();
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    final millis = (duration.inMilliseconds.remainder(1000) ~/ 100);
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}.$millis';
  }

  Future<void> _promptSaveLocation() async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );

      final xFile = XFile(widget.videoPath);
      final bytes = await xFile.readAsBytes();

      if (!mounted) return;
      navigator.pop(); // remove loading dialog

      if (!mounted) return;
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (bottomSheetContext) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Onde deseja salvar o vídeo?',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Início: ${_formatDuration(_trimStart)} | Fim: ${_formatDuration(_trimEnd)}\n'
                'Escolha como deseja exportar seu vídeo.',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(Icons.download_rounded, color: Colors.green),
                ),
                title: const Text('Baixar / Escolher local'),
                subtitle: const Text(
                  'Salvar arquivo no dispositivo ou computador',
                ),
                onTap: () async {
                  Navigator.of(bottomSheetContext).pop();
                  try {
                    await FileSaver.instance.saveFile(
                      name:
                          'terlinet_video_${DateTime.now().millisecondsSinceEpoch}',
                      bytes: bytes,
                      ext: 'mp4',
                      mimeType: MimeType.other,
                    );
                    scaffoldMessenger.showSnackBar(
                      const SnackBar(
                        content: Text('Vídeo salvo com sucesso!'),
                      ),
                    );
                    navigator.popUntil((route) => route.isFirst);
                  } catch (e) {
                    scaffoldMessenger.showSnackBar(
                      SnackBar(content: Text('Erro ao salvar arquivo: $e')),
                    );
                  }
                },
              ),
              const Divider(),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE3F2FD),
                  child: Icon(Icons.share_rounded, color: Colors.blue),
                ),
                title: const Text('Compartilhar / Enviar'),
                subtitle: const Text(
                  'Enviar para WhatsApp, Drive, Arquivos, etc.',
                ),
                onTap: () async {
                  Navigator.of(bottomSheetContext).pop();
                  try {
                    await Share.shareXFiles(
                      [XFile(widget.videoPath)],
                      text: 'Meu vídeo gravado com TerlineT Influencer',
                    );
                    navigator.popUntil((route) => route.isFirst);
                  } catch (e) {
                    scaffoldMessenger.showSnackBar(
                      SnackBar(content: Text('Erro ao compartilhar: $e')),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (navigator.canPop()) {
        navigator.pop();
      }
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Erro ao preparar vídeo: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Cortar vídeo gravado'),
        actions: [
          if (!_isLoading && _error == null)
            TextButton.icon(
              onPressed: _promptSaveLocation,
              icon: const Icon(Icons.check, color: Colors.greenAccent),
              label: const Text(
                'Salvar',
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.redAccent),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: AspectRatio(
                              aspectRatio: _controller.value.aspectRatio > 0
                                  ? _controller.value.aspectRatio
                                  : 16 / 9,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: VideoPlayer(_controller),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(20),
                        color: Colors.black87,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Início: ${_formatDuration(_trimStart)}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  'Atual: ${_formatDuration(_currentPosition)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  'Fim: ${_formatDuration(_trimEnd)}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            RangeSlider(
                              values: RangeValues(
                                _trimStart.inMilliseconds.toDouble(),
                                _trimEnd.inMilliseconds.toDouble(),
                              ),
                              min: 0,
                              max: _controller.value.duration.inMilliseconds
                                      .toDouble() >
                                      0
                                  ? _controller.value.duration.inMilliseconds
                                      .toDouble()
                                  : 1.0,
                              activeColor: Colors.redAccent,
                              inactiveColor: Colors.white24,
                              onChanged: (values) {
                                setState(() {
                                  _trimStart = Duration(
                                    milliseconds: values.start.round(),
                                  );
                                  _trimEnd = Duration(
                                    milliseconds: values.end.round(),
                                  );
                                  if (_currentPosition < _trimStart ||
                                      _currentPosition > _trimEnd) {
                                    _controller.seekTo(_trimStart);
                                  }
                                });
                              },
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton.filled(
                                  onPressed: _togglePlayPause,
                                  icon: Icon(
                                    _isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                  ),
                                  style: IconButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    backgroundColor: Colors.redAccent,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
