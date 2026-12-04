
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'camera_screen.dart';
import 'database.dart';
import 'models.dart';
import 'theme.dart';

class AddOutfitSheet extends StatefulWidget {
  const AddOutfitSheet({
    super.key,
    required this.user,
    required this.category,
  });

  final User user;
  final String category;

  @override
  State<AddOutfitSheet> createState() => _AddOutfitSheetState();
}

class _AddOutfitSheetState extends State<AddOutfitSheet> {
  final _title = TextEditingController();
  final _notes = TextEditingController();

  Uint8List? _image;
  String? _error;

  bool _saving = false;
  bool _pickingImage = false;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  // Open the camera.
  Future<void> _pick() async {
    if (_pickingImage || _saving) return;

    setState(() {
      _pickingImage = true;
      _error = null;
    });

    try {
      final bytes = await CameraScreen.takePhoto(context);

      if (bytes == null || !mounted) return;

      setState(() {
        _image = bytes;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Could not open camera. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _pickingImage = false);
      }
    }
  }

  // Select a photo from the phone gallery.
  Future<void> _pickFromGallery() async {
    if (_pickingImage || _saving) return;

    setState(() {
      _pickingImage = true;
      _error = null;
    });

    try {
      final picker = ImagePicker();

      final XFile? photo = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );

      if (photo == null || !mounted) return;

      final bytes = await photo.readAsBytes();

      if (!mounted) return;

      setState(() {
        _image = bytes;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Could not upload image. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _pickingImage = false);
      }
    }
  }

  // Save the outfit and image to SQLite.
  Future<void> _save() async {
    if (_saving || _pickingImage) return;

    if (_image == null) {
      setState(() {
        _error = 'Take or upload a photo of your outfit first.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await db.addOutfit(
        userId: widget.user.id,
        category: widget.category,
        title: _title.text,
        notes: _notes.text,
        image: _image!,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _saving = false;
        _error = 'Could not save outfit. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = aestheticById(widget.category);

    if (a == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('Please select a valid aesthetic first.'),
      );
    }

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Eyebrow('Add to wardrobe'),
                      const SizedBox(height: 4),
                      Text(
                        'New fit',
                        style: serif(30),
                      ),
                    ],
                  ),
                ),
                StylePill(aesthetic: a),
              ],
            ),

            const SizedBox(height: 18),

            // Large photo preview.
            _PhotoBox(
              image: _image,
              accent: Color(a.color),
              onTap: _pick,
              loading: _pickingImage,
            ),

            const SizedBox(height: 12),

            // Camera and gallery buttons.
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                    (_saving || _pickingImage) ? null : _pick,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Take Photo'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                    (_saving || _pickingImage)
                        ? null
                        : _pickFromGallery,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Upload'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Outfit title.
            TextField(
              controller: _title,
              enabled: !_saving,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Friday gig fit',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
            ),

            const SizedBox(height: 12),

            // Optional outfit notes.
            TextField(
              controller: _notes,
              enabled: !_saving,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText:
                'e.g. thrifted jacket, Docs, silver rings',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 12),
              ErrorBanner(_error!),
            ],

            const SizedBox(height: 20),

            // Save button.
            FilledButton.icon(
              onPressed:
              (_saving || _pickingImage) ? null : _save,
              icon: _saving
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
                  : const Icon(Icons.check_rounded),
              label: Text(
                _saving ? 'Saving...' : 'Save outfit',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Large photo preview area.
class _PhotoBox extends StatelessWidget {
  const _PhotoBox({
    required this.image,
    required this.accent,
    required this.onTap,
    required this.loading,
  });

  final Uint8List? image;
  final Color accent;
  final VoidCallback onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => SizedBox(
        height: math.min(box.maxWidth * 0.95, 380),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (image == null)
                CustomPaint(
                  foregroundPainter: _DashedBorder(
                    Colors.white.withValues(alpha: 0.22),
                  ),
                  child: ColoredBox(
                    color: Colors.white.withValues(alpha: 0.03),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accent.withValues(alpha: 0.18),
                          ),
                          child: Icon(
                            Icons.photo_camera_outlined,
                            size: 30,
                            color: readable(accent),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Add your outfit photo',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Take a photo or upload from gallery',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Image.memory(
                  image!,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (context, error, stackTrace) {
                    return const ColoredBox(
                      color: Colors.black,
                      child: Center(
                        child: Text(
                          'Unable to display image',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    );
                  },
                ),

              if (image != null)
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.refresh_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Change photo',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              if (loading)
                Container(
                  color: Colors.black.withValues(alpha: 0.45),
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),

              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: loading ? null : onTap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Dashed rounded border.
class _DashedBorder extends CustomPainter {
  _DashedBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1),
          const Radius.circular(23),
        ),
      );

    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 14) {
        canvas.drawPath(
          metric.extractPath(
            d,
            math.min(d + 8, metric.length),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) {
    return old.color != color;
  }
}
