import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/helpers/photo_download.dart';
import '../../../core/helpers/safe_url.dart';
import '../../../core/theme/carnaval_colors.dart';
import '../../../data/carnaval_content.dart';
import '../../../models/carnaval.dart';
import '../../widgets/carnaval/carnaval_ui.dart';
import '../../widgets/smart_image.dart';

class CarnavalPhotoScreen extends StatefulWidget {
  const CarnavalPhotoScreen({super.key, required this.photoId});

  final String photoId;

  @override
  State<CarnavalPhotoScreen> createState() => _CarnavalPhotoScreenState();
}

class _CarnavalPhotoScreenState extends State<CarnavalPhotoScreen> {
  final _scroll = ScrollController();
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_handleScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _handleScroll() {
    final next = _scroll.offset > 90;
    if (next != _scrolled) setState(() => _scrolled = next);
  }

  String get _shareUrl => carnavalPhotoUrl(widget.photoId);

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/carnaval');
    }
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(ClipboardData(text: _shareUrl));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Link da foto copiado.')));
  }

  Future<void> _downloadPhoto() async {
    final photo = carnavalCoveragePhotoById(widget.photoId);
    if (photo == null) return;
    final result = await PhotoDownload.download(
      url: photo.image,
      fileName: '${photo.id}.jpg',
    );
    if (!mounted) return;
    final message = switch (result) {
      'downloaded' => 'Foto baixada.',
      'opened' => 'Imagem aberta para salvar.',
      _ => 'Não foi possível baixar a foto agora.',
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final photo = carnavalCoveragePhotoById(widget.photoId);
    if (photo == null) {
      return _PhotoNotFound(onBack: _goBack);
    }
    final day = carnavalDayByNumber(photo.day);
    final polo = carnavalPoloByName(photo.poloName);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: CarnavalColors.ink,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: CarnavalColors.ink,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: _scrolled ? CarnavalColors.ink : Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            tooltip: 'Voltar',
            onPressed: _goBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(
            'Foto do Folia',
            style: TextStyle(
              color: Colors.white.withValues(alpha: _scrolled ? 0.92 : 0),
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.2,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Baixar foto',
              onPressed: _downloadPhoto,
              icon: const Icon(Icons.download_rounded),
            ),
            IconButton(
              tooltip: 'Copiar link',
              onPressed: _copyLink,
              icon: const Icon(Icons.ios_share_rounded),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: CarnavalColors.nightGlow),
              ),
            ),
            SingleChildScrollView(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.paddingOf(context).top + 58,
                20,
                MediaQuery.paddingOf(context).bottom + 40,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PhotoHero(photo: photo, day: day),
                      const SizedBox(height: 16),
                      Text(
                        photo.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          height: 1.08,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        photo.caption,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.photo_camera_outlined,
                            color: CarnavalColors.pink,
                            size: 13,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              photo.credit,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.42),
                                fontSize: 9,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      CarnavalGradientButton(
                        label: 'Baixar foto em alta resolução',
                        icon: Icons.download_rounded,
                        expand: true,
                        onPressed: _downloadPhoto,
                      ),
                      const SizedBox(height: 18),
                      if (polo != null) ...[
                        _PoloDestinationCard(
                          polo: polo,
                          dayLabel: day == null
                              ? '${photo.day.toString().padLeft(2, '0')} de fevereiro'
                              : '${day.weekday}, ${photo.day.toString().padLeft(2, '0')} de fevereiro',
                          onOpenSchedule: () =>
                              context.push('/carnaval?dia=${photo.day}'),
                        ),
                        const SizedBox(height: 16),
                      ],
                      _QrShareCard(
                        url: _shareUrl,
                        onCopy: _copyLink,
                        onExpand: () => _showQrDialog(context),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Foto registrada na rua durante o Barreiras Folia 2027. Para solicitar remoção do registro, procure a equipe Barreiras Cultura.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.36),
                          fontSize: 10,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: TextButton.icon(
                          onPressed: () => context.go('/carnaval'),
                          icon: const Icon(
                            Icons.photo_library_outlined,
                            size: 15,
                          ),
                          label: const Text(
                            'Ver outras fotos do Folia',
                            style: TextStyle(fontSize: 11),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: CarnavalColors.gold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQrDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CarnavalBrandStamp(height: 20),
                const SizedBox(height: 18),
                QrImageView(
                  data: _shareUrl,
                  version: QrVersions.auto,
                  size: 270,
                  padding: EdgeInsets.zero,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: CarnavalColors.ink,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: CarnavalColors.ink,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Aponte a câmera para abrir a foto e o destino do evento',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: CarnavalColors.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text(
                    'Fechar',
                    style: TextStyle(
                      color: CarnavalColors.ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PhotoHero extends StatelessWidget {
  const _PhotoHero({required this.photo, required this.day});

  final CarnavalCoveragePhoto photo;
  final CarnavalDay? day;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SmartImage(
              url: photo.image,
              fallbackIcon: Icons.photo_camera_back_outlined,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x33000000),
                    Color(0x00000000),
                    Color(0xB3100514),
                  ],
                  stops: [0, 0.55, 1],
                ),
              ),
            ),
            Positioned(
              top: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: CarnavalColors.ink.withValues(alpha: 0.66),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  '${day?.weekday ?? ''} ${photo.day.toString().padLeft(2, '0')} FEV',
                  style: const TextStyle(
                    color: CarnavalColors.gold,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CarnavalBrandStamp(height: 20),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: Colors.white,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        photo.poloName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          shadows: [
                            Shadow(color: Colors.black54, blurRadius: 8),
                          ],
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

class _PoloDestinationCard extends StatelessWidget {
  const _PoloDestinationCard({
    required this.polo,
    required this.dayLabel,
    required this.onOpenSchedule,
  });

  final CarnavalPolo polo;
  final String dayLabel;
  final VoidCallback onOpenSchedule;

  @override
  Widget build(BuildContext context) {
    return CarnavalGlassCard(
      radius: 22,
      padding: const EdgeInsets.all(16),
      borderColor: CarnavalColors.teal.withValues(alpha: 0.24),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          CarnavalColors.teal.withValues(alpha: 0.12),
          Colors.white.withValues(alpha: 0.035),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: CarnavalColors.teal.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: CarnavalColors.teal.withValues(alpha: 0.3),
                  ),
                ),
                child: const Icon(
                  Icons.celebration_rounded,
                  color: CarnavalColors.teal,
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DESTINO DO EVENTO',
                      style: TextStyle(
                        color: CarnavalColors.teal,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      polo.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            polo.description,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.68),
              fontSize: 11,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              CarnavalTag(
                label: polo.kicker,
                color: CarnavalColors.teal,
                filled: true,
                icon: Icons.place_rounded,
              ),
              CarnavalTag(
                label: dayLabel,
                color: CarnavalColors.gold,
                filled: true,
                icon: Icons.calendar_month_rounded,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 12,
                color: Colors.white.withValues(alpha: 0.5),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  polo.location,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.52),
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: CarnavalGradientButton(
                  label: 'Como chegar',
                  icon: Icons.near_me_rounded,
                  expand: true,
                  onPressed: () => SafeUrl.launch(polo.mapUrl),
                ),
              ),
              const SizedBox(width: 10),
              Material(
                color: Colors.white.withValues(alpha: 0.08),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onOpenSchedule,
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(
                      Icons.view_agenda_rounded,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QrShareCard extends StatelessWidget {
  const _QrShareCard({
    required this.url,
    required this.onCopy,
    required this.onExpand,
  });

  final String url;
  final VoidCallback onCopy;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          const CarnavalBrandStamp(height: 18),
          const SizedBox(height: 14),
          const Text(
            'Leve esta foto com você',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: CarnavalColors.ink,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              height: 1.15,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Aponte a câmera do celular para abrir a foto e o destino do evento.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: CarnavalColors.ink.withValues(alpha: 0.62),
              fontSize: 11,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: onExpand,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: CarnavalColors.ink.withValues(alpha: 0.1),
                ),
              ),
              child: QrImageView(
                data: url,
                version: QrVersions.auto,
                size: 196,
                padding: EdgeInsets.zero,
                backgroundColor: Colors.white,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: CarnavalColors.ink,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: CarnavalColors.ink,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Toque no QR para ampliar',
            style: TextStyle(
              color: CarnavalColors.ink.withValues(alpha: 0.42),
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Material(
            color: CarnavalColors.ink,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: onCopy,
              borderRadius: BorderRadius.circular(999),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.link_rounded, color: Colors.white, size: 16),
                    SizedBox(width: 7),
                    Text(
                      'Copiar link da foto',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SelectableText(
            url,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: CarnavalColors.ink.withValues(alpha: 0.38),
              fontSize: 8,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoNotFound extends StatelessWidget {
  const _PhotoNotFound({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CarnavalColors.ink,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Voltar',
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: CarnavalColors.nightGlow),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: const Icon(
                    Icons.qr_code_2_rounded,
                    color: CarnavalColors.gold,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Foto não encontrada',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'O link pode estar incorreto ou o registro foi removido. Volte ao Carnaval para ver as fotos por data.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.62),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                CarnavalGradientButton(
                  label: 'Ir para o Carnaval',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () => context.go('/carnaval'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
