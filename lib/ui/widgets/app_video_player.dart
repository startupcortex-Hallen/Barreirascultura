import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../core/helpers/youtube_url.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/catalog_provider.dart';
import 'smart_image.dart';

/// Player de video padrao do Barreiras Cultura.
///
/// Centraliza a reproducao do YouTube, o progresso, a tela cheia e a protecao
/// contra sobreposicao com a AppBar/Top Bar fixa das telas de detalhe.
///
/// No Android o pacote do YouTube renderiza o WebView em uma OverlayPortal
/// raiz (para suportar tela cheia). Essa camada fica acima do conteudo da rota
/// e, sem protecao, pode atravessar a AppBar durante a rolagem. Quando o player
/// cruza a area da barra fixa, ele e substituido pela miniatura e a overlay e
/// removida da arvore, mantendo a hierarquia visual correta.
class AppVideoPlayer extends StatefulWidget {
  const AppVideoPlayer({
    super.key,
    required this.videoId,
    this.mediaId,
    this.aspectRatio = 16 / 9,
    this.borderRadius = 16,
    this.protectFixedTopBar = true,
  });

  final String videoId;
  final String? mediaId;
  final double aspectRatio;
  final double borderRadius;
  final bool protectFixedTopBar;

  @override
  State<AppVideoPlayer> createState() => _AppVideoPlayerState();
}

class _AppVideoPlayerState extends State<AppVideoPlayer>
    with WidgetsBindingObserver {
  final _containerKey = GlobalKey();
  YoutubePlayerController? _controller;
  StreamSubscription<YoutubePlayerValue>? _valueSub;
  StreamSubscription<YoutubeVideoState>? _stateSub;
  ScrollPosition? _scrollPosition;
  CatalogProvider? _catalog;
  bool _error = false;
  bool _fullscreen = false;
  bool _hiddenUnderFixedBar = false;
  bool _visibilityCheckScheduled = false;
  String? _message;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  DateTime _lastSaved = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _create(notify: false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _catalog = context.read<CatalogProvider>();
    _bindScrollPosition();
    _scheduleVisibilityCheck();
  }

  @override
  void didUpdateWidget(covariant AppVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoId != widget.videoId) {
      _create();
    }
  }

  @override
  void didChangeMetrics() {
    _scheduleVisibilityCheck();
  }

  void _bindScrollPosition() {
    final position = Scrollable.maybeOf(context)?.position;
    if (identical(position, _scrollPosition)) return;
    _scrollPosition?.removeListener(_scheduleVisibilityCheck);
    _scrollPosition = position;
    _scrollPosition?.addListener(_scheduleVisibilityCheck);
  }

  void _scheduleVisibilityCheck() {
    if (_visibilityCheckScheduled) return;
    _visibilityCheckScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _visibilityCheckScheduled = false;
      _checkFixedBarOverlap();
    });
  }

  void _checkFixedBarOverlap() {
    if (!mounted || !widget.protectFixedTopBar) return;
    if (_fullscreen) {
      if (_hiddenUnderFixedBar) {
        setState(() => _hiddenUnderFixedBar = false);
      }
      return;
    }
    final playerContext = _containerKey.currentContext;
    if (playerContext == null) return;
    final box = playerContext.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final fixedTopBarBottom =
        MediaQuery.paddingOf(playerContext).top + kToolbarHeight + 2;
    final shouldHide = top < fixedTopBarBottom;
    if (shouldHide == _hiddenUnderFixedBar) return;
    setState(() => _hiddenUnderFixedBar = shouldHide);
    if (shouldHide) {
      final playerState = _controller?.value.playerState;
      if (playerState == PlayerState.playing ||
          playerState == PlayerState.buffering) {
        unawaited(_controller?.pauseVideo());
      }
      unawaited(_saveProgress());
    }
  }

  void _create({bool notify = true}) {
    _dispose();
    final controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        enableCaption: false,
        strictRelatedVideos: true,
        privacyEnhancedMode: false,
        origin: 'https://barreirascultura.app',
        videoStateUpdateInterval: 1000,
      ),
    );
    if (notify && mounted) {
      setState(() {
        _controller = controller;
        _error = false;
        _message = null;
      });
    } else {
      _controller = controller;
      _error = false;
      _message = null;
    }
    _valueSub = controller.stream.listen(_onValue);
    _stateSub = controller.videoStateStream.listen(_onState);
  }

  void _onValue(YoutubePlayerValue value) {
    if (!mounted) return;
    if (value.hasError) {
      setState(() {
        _error = true;
        _message = _messageFor(value.error);
      });
    }
    if (value.metaData.duration > Duration.zero) {
      _duration = value.metaData.duration;
    }
    if (value.playerState == PlayerState.paused) {
      unawaited(_saveProgress());
    }
    if (value.fullScreenOption.enabled != _fullscreen) {
      setState(() => _fullscreen = value.fullScreenOption.enabled);
      _applyOrientation();
      _scheduleVisibilityCheck();
    }
  }

  void _onState(YoutubeVideoState state) {
    _position = state.position;
    if (DateTime.now().difference(_lastSaved) >= const Duration(seconds: 10)) {
      unawaited(_saveProgress());
    }
  }

  Future<void> _saveProgress() async {
    final mediaId = widget.mediaId;
    final catalog = _catalog;
    if (mediaId == null || catalog == null || _position.inSeconds <= 0) return;
    _lastSaved = DateTime.now();
    await catalog.saveProgress(
      mediaId: mediaId,
      positionSeconds: _position.inSeconds,
      durationSeconds: _duration.inSeconds,
    );
  }

  void _applyOrientation() {
    if (_fullscreen) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      _restoreOrientation();
    }
  }

  Future<void> _restoreOrientation() async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  String _messageFor(YoutubeError error) {
    switch (error) {
      case YoutubeError.videoNotFound:
      case YoutubeError.cannotFindVideo:
      case YoutubeError.invalidParam:
        return 'Este video nao esta mais disponivel ou foi removido do YouTube.';
      case YoutubeError.notEmbeddable:
      case YoutubeError.sameAsNotEmbeddable:
      case YoutubeError.sameAsNotEmbeddable2:
        return 'Este video nao permite reproducao incorporada. '
            'Assista diretamente no YouTube.';
      default:
        return 'Nao foi possivel reproduzir este video agora.';
    }
  }

  void _dispose() {
    _valueSub?.cancel();
    _stateSub?.cancel();
    _valueSub = null;
    _stateSub = null;
    final controller = _controller;
    _controller = null;
    if (controller != null) unawaited(controller.close());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollPosition?.removeListener(_scheduleVisibilityCheck);
    unawaited(_saveProgress());
    _dispose();
    unawaited(_restoreOrientation());
    super.dispose();
  }

  Widget _content() {
    if (_error) {
      return _PlayerError(
        message: _message ?? 'Nao foi possivel reproduzir.',
        onRetry: _create,
      );
    }
    if (_hiddenUnderFixedBar) {
      return _VideoPoster(videoId: widget.videoId);
    }
    final controller = _controller;
    if (controller == null) {
      return Container(
        color: Colors.black,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    return RepaintBoundary(
      child: YoutubePlayer(
        key: ValueKey(widget.videoId),
        controller: controller,
        backgroundColor: Colors.black,
        autoFullScreen: true,
        enableFullScreenOnVerticalDrag: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: _containerKey,
      child: ClipRect(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: AspectRatio(
            aspectRatio: widget.aspectRatio,
            child: _content(),
          ),
        ),
      ),
    );
  }
}

class _VideoPoster extends StatelessWidget {
  const _VideoPoster({required this.videoId});

  final String videoId;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        SmartImage(
          url: YoutubeUrl.thumbnailUrl(videoId),
          fallbackIcon: Icons.play_circle_outline_rounded,
        ),
        Container(color: Colors.black.withValues(alpha: 0.18)),
        const Center(
          child: CircleAvatar(
            radius: 24,
            backgroundColor: Colors.black54,
            child: Icon(
              Icons.play_arrow_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
        ),
      ],
    );
  }
}

class _PlayerError extends StatelessWidget {
  const _PlayerError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.error,
            size: 30,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: onRetry,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white54),
            ),
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}
