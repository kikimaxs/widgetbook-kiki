import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../login/login_parts.dart' show Pressable;
import 'form_parts.dart';
import 'pictures.dart';
import 'sign_up_motion.dart';

/// The picture of a new profile: the sample photo in some [framing], or one of the avatars.
@immutable
class ProfilePicture {
  const ProfilePicture.photo(Framing this.framing) : avatar = null;
  const ProfilePicture.avatar(int this.avatar) : framing = null;

  final Framing? framing;
  final int? avatar;
}

/// The sample photo as pixels, so that it can be moved around quickly.
ui.Image takePhoto() {
  const sharpness = 3.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(sharpness);
  paintPortrait(canvas);
  final picture = recorder.endRecording();
  final image = picture.toImageSync((Framing.photo.width * sharpness).floor(), (Framing.photo.height * sharpness).floor());
  picture.dispose();
  return image;
}

/// Where the photo lies when it is framed in a circle around [centre].
Rect _placed(Offset centre, double radius, Framing framing) {
  final scale = radius / Framing.radius;
  final size = Framing.photo * (framing.zoom * scale);
  return Rect.fromCenter(center: centre + framing.shift * scale, width: size.width, height: size.height);
}

void _paintFramed(Canvas canvas, Offset centre, double radius, Framing framing, ui.Image photo) => canvas.drawImageRect(
  photo,
  Rect.fromLTWH(0, 0, photo.width.toDouble(), photo.height.toDouble()),
  _placed(centre, radius, framing),
  Paint()..filterQuality = FilterQuality.medium,
);

/// A [ProfilePicture] in a circle.
class RoundPicture extends StatelessWidget {
  const RoundPicture(this.picture, {super.key, required this.photo, required this.size});

  final ProfilePicture picture;
  final ui.Image photo;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _RoundPainter(picture, photo));
}

class _RoundPainter extends CustomPainter {
  const _RoundPainter(this.picture, this.photo);

  final ProfilePicture picture;
  final ui.Image photo;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipPath(Path()..addOval(Offset.zero & size));
    final framing = picture.framing;
    if (framing != null) {
      _paintFramed(canvas, size.center(Offset.zero), size.width / 2, framing, photo);
    } else {
      paintPerson(canvas, size.width, avatars[picture.avatar!]);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RoundPainter old) => old.picture != picture;
}

/// The window in which a photo is moved and zoomed behind a round hole.
class PhotoEditor extends StatefulWidget {
  const PhotoEditor({
    super.key,
    required this.photo,
    required this.framing,
    required this.onChanged,
    required this.onCancel,
    required this.onSave,
  });

  static const size = Size(640, 484);

  /// The middle of the round hole.
  static const hole = Offset(206, 229);
  static const holeSize = 224.0;

  final ui.Image photo;
  final Framing framing;
  final ValueChanged<Framing> onChanged;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  State<PhotoEditor> createState() => _PhotoEditorState();
}

class _PhotoEditorState extends State<PhotoEditor> {
  var _dragging = false;

  Widget _line(double left, double middle, Widget child) => Positioned(
    left: left,
    top: middle - 12,
    height: 24,
    child: Align(alignment: Alignment.centerLeft, child: child),
  );

  Widget _small(double middle, double size, String label) => Positioned(
    left: 410,
    top: middle - size / 2,
    height: size,
    child: Row(
      children: [
        Container(
          foregroundDecoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0x1F1B1440)),
          ),
          child: RoundPicture(ProfilePicture.photo(widget.framing), photo: widget.photo, size: size),
        ),
        const SizedBox(width: 12),
        Text(label, style: words(13, muted, FontWeight.w500)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Focus(
    autofocus: true,
    onKeyEvent: (_, event) {
      if (event is! KeyDownEvent || event.logicalKey != LogicalKeyboardKey.escape) return KeyEventResult.ignored;
      widget.onCancel();
      return KeyEventResult.handled;
    },
    child: Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      label: 'Edit your photo',
      child: Container(
        width: PhotoEditor.size.width,
        height: PhotoEditor.size.height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [BoxShadow(color: Color(0x47130B33), blurRadius: 60, offset: Offset(0, 26))],
        ),
        child: Stack(
          children: [
            _line(26, 38, Text('Edit your photo', style: words(18.5, ink, FontWeight.w700))),
            _line(26, 64, Text('Drag to reposition, zoom to frame your face.', style: words(13.5, muted))),
            Positioned(
              left: 581,
              top: 25,
              width: 32,
              height: 32,
              child: Semantics(
                label: 'Close',
                child: Pressable(
                  key: const ValueKey('editor-close'),
                  onTap: widget.onCancel,
                  builder: (lit) => DecoratedBox(
                    decoration: BoxDecoration(shape: BoxShape.circle, color: lit ? const Color(0xFFF1F0F6) : Colors.white),
                    child: const Icon(Icons.close, size: 18, color: muted),
                  ),
                ),
              ),
            ),
            Positioned(left: 26, top: 94, width: 360, height: 270, child: _crop()),
            const Positioned(left: 26, top: 380, child: Icon(Icons.zoom_out, size: 17, color: faint)),
            Positioned(left: 44, top: 372, width: 277, height: 32, child: _slider(context)),
            const Positioned(left: 323, top: 380, child: Icon(Icons.zoom_in, size: 17, color: faint)),
            Positioned(
              right: PhotoEditor.size.width - 386,
              top: 376,
              height: 24,
              child: Center(child: Text('${widget.framing.zoom.toStringAsFixed(1)}×', style: words(13, muted, FontWeight.w600))),
            ),
            _line(26, 441, Text('Only the circle is saved.', style: words(12.5, faint))),
            _line(410, 103, Text('PREVIEW', style: words(11, faint, FontWeight.w600).copyWith(letterSpacing: 1.1))),
            _small(166, 91, 'Profile'),
            _small(248, 56, 'Posts'),
            _small(302, 36, 'Comments'),
            Positioned(left: 410, top: 345, width: 204, height: 53, child: _file()),
            Positioned(
              left: 393,
              top: 422,
              width: 80,
              height: 40,
              child: QuietButton('Cancel', key: const ValueKey('editor-cancel'), size: 13.5, onTap: widget.onCancel),
            ),
            Positioned(
              left: 482,
              top: 422,
              width: 132,
              height: 40,
              child: MainButton('Save photo', key: const ValueKey('editor-save'), radius: 12, size: 13.5, onTap: widget.onSave),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _crop() => MouseRegion(
    cursor: _dragging ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
    child: GestureDetector(
      key: const ValueKey('crop'),
      onPanStart: (_) => setState(() => _dragging = true),
      onPanUpdate: (details) => widget.onChanged(widget.framing.movedBy(details.delta)),
      onPanEnd: (_) => setState(() => _dragging = false),
      onPanCancel: () => setState(() => _dragging = false),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _CropPainter(widget.framing, widget.photo, grid: _dragging)),
            ),
            Positioned(
              right: 10,
              bottom: 10,
              child: Ease(
                value: _dragging ? 0 : 1,
                from: 1,
                builder: (t, child) => Opacity(opacity: t, child: child),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(9, 5, 11, 5),
                  decoration: BoxDecoration(color: const Color(0x80231D2B), borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      const Icon(Icons.open_with, size: 13, color: Colors.white),
                      const SizedBox(width: 5),
                      Text('Drag to reposition', style: words(11.5, Colors.white, FontWeight.w500)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _slider(BuildContext context) => SliderTheme(
    data: const SliderThemeData(
      trackHeight: 4,
      activeTrackColor: violet,
      inactiveTrackColor: Color(0xFFE6E4EC),
      overlayColor: Color(0x1F6D59F0),
      thumbShape: _RingThumb(),
      overlayShape: RoundSliderOverlayShape(overlayRadius: 16),
      trackShape: RoundedRectSliderTrackShape(),
    ),
    child: Slider(
      key: const ValueKey('zoom'),
      min: 1,
      max: Framing.maxZoom,
      value: widget.framing.zoom,
      semanticFormatterCallback: (value) => 'Zoom ${value.toStringAsFixed(1)} times',
      onChanged: (value) => widget.onChanged(widget.framing.zoomedTo(value)),
    ),
  );

  Widget _file() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11),
    decoration: BoxDecoration(
      color: const Color(0xFFF7F6FB),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE8E6F0)),
    ),
    child: Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(color: const Color(0xFFE9E5FE), borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.image_outlined, size: 16, color: violet),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(photoName, maxLines: 1, overflow: TextOverflow.ellipsis, style: words(12.5, ink, FontWeight.w600)),
              Text('2.4 MB · 4032 × 2268', maxLines: 1, overflow: TextOverflow.ellipsis, style: words(11.5, faint)),
            ],
          ),
        ),
      ],
    ),
  );
}

const photoName = 'IMG_2041.jpg';

class _RingThumb extends SliderComponentShape {
  const _RingThumb();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size.square(22);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) => context.canvas
    ..drawCircle(
      center + const Offset(0, 2),
      11,
      Paint()
        ..color = const Color(0x331B1440)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    )
    ..drawCircle(center, 11, Paint()..color = violet)
    ..drawCircle(center, 9, Paint()..color = Colors.white);
}

class _CropPainter extends CustomPainter {
  const _CropPainter(this.framing, this.photo, {required this.grid});

  final Framing framing;
  final ui.Image photo;
  final bool grid;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    final centre = size.center(Offset.zero);
    const radius = PhotoEditor.holeSize / 2 - 1.2;
    canvas
      ..drawRect(area, portraitWall(_placed(centre, Framing.radius, framing)))
      ..save()
      ..clipRect(area);
    _paintFramed(canvas, centre, Framing.radius, framing, photo);
    canvas
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(area)
          ..addOval(Rect.fromCircle(center: centre, radius: radius)),
        Paint()..color = const Color(0x94191222),
      )
      ..drawCircle(
        centre,
        radius,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      )
      ..restore();
    if (!grid) return;
    final thirds = Paint()
      ..color = const Color(0x66FFFFFF)
      ..strokeWidth = 0.9;
    canvas
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: centre, radius: radius)));
    for (final k in const [-1, 1]) {
      final d = k * radius / 3;
      canvas
        ..drawLine(centre + Offset(d, -radius), centre + Offset(d, radius), thirds)
        ..drawLine(centre + Offset(-radius, d), centre + Offset(radius, d), thirds);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CropPainter old) => old.framing != framing || old.grid != grid;
}
