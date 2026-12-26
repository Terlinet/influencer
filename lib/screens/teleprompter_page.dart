import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'video_trim_page.dart';

class TeleprompterPage extends StatefulWidget {
  const TeleprompterPage({super.key, required this.script});

  final String script;

  @override
  State<TeleprompterPage> createState() => _TeleprompterPageState();
}

class _TeleprompterPageState extends State<TeleprompterPage>
    with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  CameraDescription? _selectedCamera;
  Timer? _scrollTimer;
  Timer? _recordingTimer;
  String? _cameraError;
  bool _isCameraLoading = true;
  bool _isPlaying = false;
  bool _isRecording = false;
  int _recordingSeconds = 0;
  int _cameraSession = 0;
  double _scrollSpeed = 35;
  double _fontSize = 30;
  double _backgroundDim = 0.2; // Background dimming / focus effect

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadCameras();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollTimer?.cancel();
    _scrollTimer = null;
    _recordingTimer?.cancel();
    _recordingTimer = null;
    _scrollController.dispose();
    _cameraSession++;
    final cameraController = _cameraController;
    _cameraController = null;
    if (cameraController != null) unawaited(cameraController.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _cameraSession++;
      _stopScrolling();
      _recordingTimer?.cancel();
      _recordingTimer = null;
      if (_isRecording) {
        _isRecording = false;
      }
      final cameraController = _cameraController;
      _cameraController = null;
      if (mounted) {
        setState(() {
          _isCameraLoading = true;
        });
      }
      if (cameraController != null) unawaited(cameraController.dispose());
    } else if (state == AppLifecycleState.resumed &&
        _selectedCamera != null &&
        _cameraController == null) {
      unawaited(_openCamera(_selectedCamera!));
    }
  }

  Future<void> _loadCameras() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        throw CameraException(
          'NoCamerasAvailable',
          'Nenhuma câmera foi encontrada neste dispositivo.',
        );
      }

      _selectedCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras.first,
      );
      await _openCamera(_selectedCamera!);
    } catch (error) {
      _showCameraError(error);
    }
  }

  Future<void> _openCamera(CameraDescription description) async {
    final session = ++_cameraSession;
    if (mounted) {
      setState(() {
        _isCameraLoading = true;
        _cameraError = null;
      });
    }

    final previousController = _cameraController;
    _cameraController = null;
    if (previousController != null) await previousController.dispose();
    if (!mounted || session != _cameraSession) return;

    final controller = CameraController(
      description,
      ResolutionPreset.high,
      enableAudio: true,
    );
    _cameraController = controller;

    try {
      await controller.initialize();
      if (!mounted || session != _cameraSession) {
        await controller.dispose();
        return;
      }
      _selectedCamera = description;
      setState(() {
        _isCameraLoading = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && session == _cameraSession) _startScrolling();
      });
    } catch (error) {
      await controller.dispose();
      if (!mounted || session != _cameraSession) return;
      _cameraController = null;
      _showCameraError(error);
    }
  }

  void _showCameraError(Object error) {
    if (!mounted) return;
    setState(() {
      _isCameraLoading = false;
      _cameraError = switch (error) {
        CameraException(code: 'CameraAccessDenied') =>
          'Permita o acesso à câmera e microfone nas configurações do dispositivo.',
        CameraException(code: 'CameraAccessDeniedWithoutPrompt') =>
          'O acesso à câmera e microfone está bloqueado.',
        CameraException(code: 'CameraAccessRestricted') =>
          'O acesso à câmera está restrito.',
        CameraException(code: 'NoCamerasAvailable') =>
          'Nenhuma câmera foi encontrada neste dispositivo.',
        _ => 'Não foi possível iniciar a câmera: $error',
      };
    });
  }

  Future<void> _switchCamera() async {
    if (_isCameraLoading || _cameras.length < 2) return;
    final currentIndex = _cameras.indexOf(_selectedCamera!);
    final nextCamera = _cameras[(currentIndex + 1) % _cameras.length];
    _stopScrolling();
    await _openCamera(nextCamera);
  }

  void _startScrolling() {
    _scrollTimer?.cancel();
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.atEdge &&
        _scrollController.position.pixels > 0) {
      _scrollController.jumpTo(0);
    }
    setState(() {
      _isPlaying = true;
    });
    _scrollTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (!_scrollController.hasClients) return;
      final position = _scrollController.position;
      final nextOffset = position.pixels + (_scrollSpeed * 0.03);
      if (nextOffset >= position.maxScrollExtent) {
        _scrollController.jumpTo(position.maxScrollExtent);
        timer.cancel();
        if (mounted) {
          setState(() {
            _isPlaying = false;
          });
        }
      } else {
        _scrollController.jumpTo(nextOffset);
      }
    });
  }

  void _stopScrolling() {
    _scrollTimer?.cancel();
    _scrollTimer = null;
    if (_isPlaying && mounted) {
      setState(() {
        _isPlaying = false;
      });
    }
  }

  void _toggleScrolling() {
    if (_isPlaying) {
      _stopScrolling();
    } else {
      _startScrolling();
    }
  }

  void _toggleBackgroundEffect() {
    setState(() {
      if (_backgroundDim <= 0.0) {
        _backgroundDim = 0.35;
      } else if (_backgroundDim <= 0.35) {
        _backgroundDim = 0.6;
      } else {
        _backgroundDim = 0.0;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _backgroundDim == 0.0
              ? 'Efeito de fundo desativado'
              : _backgroundDim == 0.35
                  ? 'Fundo esmaecido (Destaque moderado)'
                  : 'Fundo escurecido (Foco máximo)',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _toggleRecording() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;

    if (_isRecording) {
      try {
        final file = await controller.stopVideoRecording();
        _recordingTimer?.cancel();
        _recordingTimer = null;
        setState(() {
          _isRecording = false;
          _recordingSeconds = 0;
        });

        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => VideoTrimPage(videoPath: file.path),
          ),
        );
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao parar gravação: $error')),
        );
      }
    } else {
      try {
        await controller.startVideoRecording();
        setState(() {
          _isRecording = true;
          _recordingSeconds = 0;
        });
        _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (mounted) {
            setState(() {
              _recordingSeconds++;
            });
          }
        });
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao iniciar gravação: $error')),
        );
      }
    }
  }

  String _formatRecordingTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final controller = _cameraController;
    final cameraReady = controller?.value.isInitialized == true;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (cameraReady) Positioned.fill(child: CameraPreview(controller!)),
          if (cameraReady)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: _backgroundDim),
              ),
            ),
          SafeArea(
            child: _cameraError != null
                ? _buildCameraError()
                : _isCameraLoading
                    ? _buildLoading()
                    : _buildTeleprompter(),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return Column(
      children: [
        _buildTopBar(),
        const Expanded(
          child: Center(child: CircularProgressIndicator(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildCameraError() {
    return Column(
      children: [
        _buildTopBar(),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.no_photography_outlined,
                    color: Colors.white,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _cameraError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _selectedCamera == null
                        ? _loadCameras
                        : () => _openCamera(_selectedCamera!),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tentar novamente'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTeleprompter() {
    return Column(
      children: [
        _buildTopBar(),
        if (_isRecording)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            color: Colors.red.withValues(alpha: 0.8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.fiber_manual_record,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  'GRAVANDO: ${_formatRecordingTime(_recordingSeconds)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                controller: _scrollController,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Center(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 22,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.46),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        widget.script,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: _fontSize,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        _buildControls(),
      ],
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Voltar',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: Colors.white),
          ),
          const Expanded(
            child: Text(
              'TELEPROMPTER',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Alternar câmera',
            onPressed: _cameras.length < 2 ? null : _switchCamera,
            icon: const Icon(Icons.flip_camera_ios_outlined),
            color: Colors.white,
            disabledColor: Colors.white38,
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      color: Colors.black.withValues(alpha: 0.82),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: _toggleRecording,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                  child: Center(
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: _isRecording
                            ? BoxShape.rectangle
                            : BoxShape.circle,
                        borderRadius: _isRecording
                            ? BorderRadius.circular(8)
                            : null,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton(
                tooltip: 'Efeito Fundo em Destaque',
                onPressed: _toggleBackgroundEffect,
                icon: Icon(
                  _backgroundDim > 0
                      ? Icons.portrait_rounded
                      : Icons.portrait_outlined,
                  color: _backgroundDim > 0 ? Colors.greenAccent : Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: _isPlaying ? 'Pausar' : 'Constante' 'Pausar',
                onPressed: _toggleScrolling,
                icon: Icon(
                  _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(width: 8),
              const Text('Velocidade', style: TextStyle(color: Colors.white70)),
              Expanded(
                child: Slider(
                  min: 15,
                  max: 100,
                  divisions: 17,
                  value: _scrollSpeed,
                  label: '${_scrollSpeed.round()}',
                  onChanged: (value) => setState(() => _scrollSpeed = value),
                ),
              ),
              IconButton(
                tooltip: 'Aumentar texto',
                onPressed: _fontSize >= 48
                    ? null
                    : () => setState(() => _fontSize += 2),
                icon: const Icon(Icons.text_increase, color: Colors.white),
              ),
              IconButton(
                tooltip: 'Diminuir texto',
                onPressed: _fontSize <= 20
                    ? null
                    : () => setState(() => _fontSize -= 2),
                icon: const Icon(Icons.text_decrease, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
