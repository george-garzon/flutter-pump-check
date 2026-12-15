part of 'dashboard_screen.dart';

class _StatsShareScreen extends StatefulWidget {
  final MetricPeriod initialPeriod;
  final _StatsShareData shareData;

  const _StatsShareScreen({
    required this.initialPeriod,
    required this.shareData,
  });

  @override
  State<_StatsShareScreen> createState() => _StatsShareScreenState();
}

class _StatsShareScreenState extends State<_StatsShareScreen> {
  final GlobalKey _previewKey = GlobalKey();
  final ImagePicker _imagePicker = ImagePicker();
  late MetricPeriod _period = widget.initialPeriod;
  var _backgroundIndex = 0;
  var _largeType = true;
  var _squareFormat = false;
  var _saving = false;
  var _renderingExport = false;
  File? _customBackground;
  var _transparentBackground = false;

  static const _backgrounds = [
    _ShareBackground(
      name: 'Gradient',
      start: Color(0xFF17110E),
      end: Color(0xFFB85C38),
      textColor: ClaudePalette.cream,
    ),
    _ShareBackground(
      name: 'Light',
      start: Color(0xFFFFF2E3),
      end: Color(0xFFFFB28C),
      textColor: ClaudePalette.charcoal,
    ),
    _ShareBackground(
      name: 'Night',
      start: Color(0xFF090909),
      end: Color(0xFF202124),
      textColor: ClaudePalette.cream,
      checker: true,
    ),
  ];

  _MetricAggregate get _aggregate => widget.shareData.aggregateFor(_period);
  _ShareBackground get _background => _backgrounds[_backgroundIndex];
  Color get _textColor {
    if (_transparentBackground || _customBackground != null) {
      return ClaudePalette.cream;
    }
    return _background.textColor;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0C),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.dimensions.values.s24,
                context.dimensions.values.s20,
                context.dimensions.values.s24,
                context.dimensions.values.s0,
              ),
              child: Row(
                children: [
                  _roundButton(
                    icon: Icons.close,
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close',
                  ),
                  const Spacer(),
                  _roundTextButton(
                    label: _periodBadge,
                    onPressed: _cyclePeriod,
                    tooltip: 'Change stats range',
                  ),
                  SizedBox(width: context.dimensions.values.s12),
                  _roundTextButton(
                    label: 'A',
                    onPressed: () => setState(() => _largeType = !_largeType),
                    tooltip: 'Toggle text size',
                  ),
                  SizedBox(width: context.dimensions.values.s12),
                  _roundButton(
                    icon: _squareFormat
                        ? Icons.phone_iphone
                        : Icons.crop_square,
                    onPressed: () =>
                        setState(() => _squareFormat = !_squareFormat),
                    tooltip: _squareFormat
                        ? 'Use full-screen size'
                        : 'Use 1:1 size',
                  ),
                  SizedBox(width: context.dimensions.values.s12),
                  _roundButton(
                    icon: Icons.photo_library_outlined,
                    onPressed: _showBackgroundMenu,
                    tooltip: 'Choose background',
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    context.dimensions.values.s24,
                    context.dimensions.values.s24,
                    context.dimensions.values.s24,
                    context.dimensions.values.s16,
                  ),
                  child: AspectRatio(
                    aspectRatio: _squareFormat ? 1 : 9 / 16,
                    child: RepaintBoundary(
                      key: _previewKey,
                      child: _statsPreview(),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.dimensions.values.s26,
                context.dimensions.values.s8,
                context.dimensions.values.s26,
                context.dimensions.values.s24,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _socialButton(
                    label: 'Instagram',
                    child: const _InstagramGlyph(),
                    onPressed: () => _comingSoon('Instagram'),
                  ),
                  _socialButton(
                    label: 'Snap',
                    child: const _SnapGlyph(),
                    onPressed: () => _comingSoon('Snapchat'),
                  ),
                  _socialButton(
                    label: 'Facebook',
                    child: const _FacebookGlyph(),
                    onPressed: () => _comingSoon('Facebook'),
                  ),
                  _socialButton(
                    label: 'Save',
                    child: Icon(
                      Icons.file_download_outlined,
                      color: Colors.white,
                      size: context.dimensions.values.s34,
                    ),
                    onPressed: _saving ? null : _savePreview,
                  ),
                  _socialButton(
                    label: 'Share',
                    child: Icon(
                      Icons.ios_share,
                      color: Colors.white,
                      size: context.dimensions.values.s34,
                    ),
                    onPressed: _saving ? null : _sharePreview,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statsPreview() {
    final textColor = _textColor;
    final calories = NumberFormat.decimalPattern().format(_aggregate.calories);
    final minutes = NumberFormat.decimalPattern().format(_aggregate.minutes);
    final titleSize = _largeType
        ? (_squareFormat ? context.textSizes.s66 : context.textSizes.s84)
        : (_squareFormat ? context.textSizes.s52 : context.textSizes.s66);
    final subtitleSize = _largeType
        ? context.textSizes.s25
        : context.textSizes.s21;

    return ClipRRect(
      borderRadius: BorderRadius.circular(_squareFormat ? 28 : 34),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!_transparentBackground && _customBackground == null)
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_background.start, _background.end],
                ),
              ),
            ),
          if (!_transparentBackground && _customBackground != null)
            Image.file(_customBackground!, fit: BoxFit.cover),
          if (_transparentBackground && !_renderingExport)
            const CustomPaint(painter: _CheckerPainter()),
          if (!_transparentBackground)
            Container(color: Colors.black.withValues(alpha: 0.18)),
          Padding(
            padding: EdgeInsets.all(context.dimensions.values.s28),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.dimensions.values.s14,
                      vertical: context.dimensions.values.s8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(
                        context.dimensions.values.pill,
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Text(
                      _periodLabel,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'calories burned',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.88),
                    fontSize: subtitleSize,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: context.dimensions.values.s8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    calories,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: textColor,
                      fontSize: titleSize,
                      fontWeight: FontWeight.w300,
                      height: 0.95,
                    ),
                  ),
                ),
                SizedBox(height: context.dimensions.values.s12),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: context.dimensions.values.s12,
                  runSpacing: context.dimensions.values.s8,
                  children: [
                    _previewMetric('$minutes min'),
                    _previewMetric(
                      '${widget.shareData.longestStreak} day streak',
                    ),
                    _previewMetric('${_aggregate.days} active days'),
                  ],
                ),
                const Spacer(),
                if (!_squareFormat)
                  Container(
                    padding: EdgeInsets.all(context.dimensions.values.s16),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(
                        context.dimensions.values.s22,
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Column(
                      children: [
                        _miniStat('Best week', widget.shareData.bestWeek),
                        SizedBox(height: context.dimensions.values.s8),
                        _miniStat('Best month', widget.shareData.bestMonth),
                      ],
                    ),
                  ),
                SizedBox(height: context.dimensions.values.s28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.local_fire_department,
                      color: textColor,
                      size: context.dimensions.values.s26,
                    ),
                    SizedBox(width: context.dimensions.values.s8),
                    Text(
                      'Burn Camp',
                      style: TextStyle(
                        color: textColor,
                        fontSize: context.textSizes.s27,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _previewMetric(String value) {
    return Text(
      value,
      style: TextStyle(
        color: _textColor.withValues(alpha: 0.88),
        fontSize: context.textSizes.s21,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _miniStat(String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            color: _textColor.withValues(alpha: 0.72),
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(width: context.dimensions.values.s10),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: _textColor, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  Widget _roundButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: context.dimensions.values.s58,
            height: context.dimensions.values.s58,
            child: Icon(
              icon,
              color: Colors.white,
              size: context.dimensions.values.s30,
            ),
          ),
        ),
      ),
    );
  }

  Widget _roundTextButton({
    required String label,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: context.dimensions.values.s58,
            height: context.dimensions.values.s58,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: context.textSizes.s19,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _socialButton({
    required String label,
    required Widget child,
    required VoidCallback? onPressed,
  }) {
    return Tooltip(
      message: label,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Container(
          width: context.dimensions.values.s64,
          height: context.dimensions.values.s64,
          decoration: BoxDecoration(
            color: Colors.black,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }

  Future<void> _sharePreview() async {
    try {
      final file = await _writePreviewPng(toDocuments: false);
      await SharePlus.instance.share(
        ShareParams(
          text: _shareText,
          files: [XFile(file.path, mimeType: 'image/png')],
          fileNameOverrides: ['burn-camp-stats.png'],
          sharePositionOrigin: _shareOriginForPlatform(),
        ),
      );
    } catch (e) {
      _showSnack('Share failed: $e');
    }
  }

  Future<void> _savePreview() async {
    setState(() => _saving = true);
    try {
      final file = await _writePreviewPng(toDocuments: true);
      _showSnack('Saved stats image to ${file.path}');
    } catch (e) {
      _showSnack('Save failed: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<File> _writePreviewPng({required bool toDocuments}) async {
    if (_transparentBackground && !_renderingExport) {
      setState(() => _renderingExport = true);
    }
    await WidgetsBinding.instance.endOfFrame;
    try {
      final boundary =
          _previewKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        throw StateError('Stats preview is not ready yet.');
      }

      final image = await boundary.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData?.buffer.asUint8List();
      if (bytes == null) {
        throw StateError('Could not render stats image.');
      }

      final directory = toDocuments
          ? await getApplicationDocumentsDirectory()
          : await getTemporaryDirectory();
      final timestamp = DateFormat('yyyyMMdd-HHmmss').format(DateTime.now());
      final file = File('${directory.path}/burn-camp-stats-$timestamp.png');
      return await file.writeAsBytes(bytes, flush: true);
    } finally {
      if (_renderingExport && mounted) {
        setState(() => _renderingExport = false);
      }
    }
  }

  void _cyclePeriod() {
    final values = MetricPeriod.values;
    final nextIndex = (values.indexOf(_period) + 1) % values.length;
    setState(() => _period = values[nextIndex]);
  }

  Future<void> _showBackgroundMenu() {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xEE161616),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.dimensions.values.s24),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              context.dimensions.values.s24,
              context.dimensions.values.s18,
              context.dimensions.values.s24,
              _adAwareBottomPadding(context, context.dimensions.values.s24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: context.dimensions.values.s42,
                  height: context.dimensions.values.s4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(
                      context.dimensions.values.pill,
                    ),
                  ),
                ),
                SizedBox(height: context.dimensions.values.s18),
                _backgroundOption(
                  icon: Icons.camera_alt_outlined,
                  title: 'Camera',
                  onTap: () => _pickBackground(ImageSource.camera),
                ),
                _backgroundOption(
                  icon: Icons.photo_library_outlined,
                  title: 'Camera roll',
                  onTap: () => _pickBackground(ImageSource.gallery),
                ),
                _backgroundOption(
                  icon: Icons.texture_outlined,
                  title: 'Transparent',
                  onTap: _useTransparentBackground,
                ),
                _backgroundOption(
                  icon: Icons.gradient_outlined,
                  title: 'App background',
                  onTap: _cycleBackgroundFromSheet,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _backgroundOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: Colors.white,
        size: context.dimensions.values.s28,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontSize: context.textSizes.s22,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: () {
        Navigator.of(context).pop();
        onTap();
      },
    );
  }

  Future<void> _pickBackground(ImageSource source) async {
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 92,
      );
      if (image == null) return;
      setState(() {
        _customBackground = File(image.path);
        _transparentBackground = false;
      });
    } catch (e) {
      _showSnack('Could not pick image: $e');
    }
  }

  void _useTransparentBackground() {
    setState(() {
      _customBackground = null;
      _transparentBackground = true;
    });
  }

  void _cycleBackgroundFromSheet() {
    _cycleBackground();
    _showSnack('Using ${_background.name} background.');
  }

  void _cycleBackground() {
    setState(() {
      _backgroundIndex = (_backgroundIndex + 1) % _backgrounds.length;
      _customBackground = null;
      _transparentBackground = false;
    });
  }

  void _comingSoon(String appName) {
    _showSnack('$appName sharing is coming soon. Use Share or Save for now.');
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Rect? _shareOriginForPlatform() {
    if (defaultTargetPlatform != TargetPlatform.iOS) return null;
    return const Rect.fromLTWH(1, 1, 1, 1);
  }

  String get _shareText {
    final calories = NumberFormat.decimalPattern().format(_aggregate.calories);
    final minutes = NumberFormat.decimalPattern().format(_aggregate.minutes);
    return 'Burn Camp ${_periodLabel.toLowerCase()}: $calories calories burned and $minutes minutes trained.';
  }

  String get _periodLabel {
    switch (_period) {
      case MetricPeriod.today:
        return 'Today';
      case MetricPeriod.yesterday:
        return 'Yesterday';
      case MetricPeriod.week:
        return 'This week';
      case MetricPeriod.month:
        return 'This month';
    }
  }

  String get _periodBadge {
    switch (_period) {
      case MetricPeriod.today:
        return '1D';
      case MetricPeriod.yesterday:
        return 'Y';
      case MetricPeriod.week:
        return '7D';
      case MetricPeriod.month:
        return '30';
    }
  }
}

class _ShareBackground {
  final String name;
  final Color start;
  final Color end;
  final Color textColor;
  final bool checker;

  const _ShareBackground({
    required this.name,
    required this.start,
    required this.end,
    required this.textColor,
    this.checker = false,
  });
}

class _CheckerPainter extends CustomPainter {
  const _CheckerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const square = 34.0;
    final dark = Paint()..color = const Color(0xFF242424);
    final light = Paint()..color = const Color(0xFF3B3B3B);

    for (var y = 0.0; y < size.height; y += square) {
      for (var x = 0.0; x < size.width; x += square) {
        final useLight = ((x / square).floor() + (y / square).floor()).isEven;
        canvas.drawRect(
          Rect.fromLTWH(x, y, square, square),
          useLight ? light : dark,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _InstagramGlyph extends StatelessWidget {
  const _InstagramGlyph();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.dimensions.values.s38,
      height: context.dimensions.values.s38,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.dimensions.values.s11),
        gradient: const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            Color(0xFFFFD600),
            Color(0xFFFF7A00),
            Color(0xFFFF0069),
            Color(0xFFD300C5),
            Color(0xFF7638FA),
          ],
        ),
      ),
      child: Icon(
        Icons.camera_alt,
        color: Colors.white,
        size: context.dimensions.values.s24,
      ),
    );
  }
}

class _SnapGlyph extends StatelessWidget {
  const _SnapGlyph();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.dimensions.values.s38,
      height: context.dimensions.values.s38,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFC00),
        borderRadius: BorderRadius.circular(context.dimensions.values.s10),
      ),
      child: Center(
        child: Text('👻', style: TextStyle(fontSize: context.textSizes.s22)),
      ),
    );
  }
}

class _FacebookGlyph extends StatelessWidget {
  const _FacebookGlyph();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.dimensions.values.s38,
      height: context.dimensions.values.s38,
      decoration: const BoxDecoration(
        color: Color(0xFF1877F2),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          'f',
          style: TextStyle(
            color: Colors.white,
            fontSize: context.textSizes.s32,
            fontWeight: FontWeight.w900,
            height: context.dimensions.values.s1,
          ),
        ),
      ),
    );
  }
}
