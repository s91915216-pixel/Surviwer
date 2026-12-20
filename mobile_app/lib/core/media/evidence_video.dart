import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Opens an already-authorized server URL or retained local evidence file.
class EvidenceVideo extends StatefulWidget {
  const EvidenceVideo({super.key, required this.source, this.isLocal = false});
  final String source;
  final bool isLocal;
  @override
  State<EvidenceVideo> createState() => _EvidenceVideoState();
}

class _EvidenceVideoState extends State<EvidenceVideo> {
  VideoPlayerController? _controller;
  bool _failed = false;
  int _generation = 0;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant EvidenceVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source != widget.source ||
        oldWidget.isLocal != widget.isLocal)
      _load();
  }

  Future<void> _load() async {
    final generation = ++_generation;
    final old = _controller;
    _controller = null;
    await old?.dispose();
    final controller = widget.isLocal
        ? VideoPlayerController.file(File(widget.source))
        : VideoPlayerController.networkUrl(Uri.parse(widget.source));
    try {
      await controller.initialize();
      if (!mounted || generation != _generation) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _failed = false;
      });
    } catch (_) {
      await controller.dispose();
      if (mounted && generation == _generation) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _generation++;
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (_failed)
      return TextButton.icon(
        onPressed: () {
          setState(() => _failed = false);
          _load();
        },
        icon: const Icon(Icons.refresh),
        label: const Text('Video unavailable. Retry'),
      );
    if (controller == null)
      return const SizedBox(
        height: 100,
        child: Center(child: CircularProgressIndicator()),
      );
    return Column(
      children: [
        AspectRatio(
          aspectRatio: controller.value.aspectRatio,
          child: VideoPlayer(controller),
        ),
        VideoProgressIndicator(controller, allowScrubbing: true),
        ValueListenableBuilder<VideoPlayerValue>(
          valueListenable: controller,
          builder: (context, value, child) => IconButton(
            tooltip: value.isPlaying
                ? 'Pause evidence video'
                : 'Play evidence video',
            onPressed: () async {
              if (controller.value.isPlaying) {
                await controller.pause();
              } else {
                if (controller.value.duration > Duration.zero &&
                    controller.value.position >= controller.value.duration) {
                  await controller.seekTo(Duration.zero);
                }
                await controller.play();
              }
            },
            icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
          ),
        ),
      ],
    );
  }
}
