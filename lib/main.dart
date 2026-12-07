import 'dart:ui' as ui;

import 'package:advance_flutter/core/widgets/rgb_plane_button.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(backgroundColor: Colors.grey, body: TouchPainterScreen()),
    );
  }
}

class TouchPainterScreen extends StatefulWidget {
  const TouchPainterScreen({super.key});

  @override
  State<TouchPainterScreen> createState() => _TouchPainterScreenState();
}

class _TouchPainterScreenState extends State<TouchPainterScreen> {
  // Store multiple draw
  List<Map<String, dynamic>> draws = [];
  List<Offset> currentStroke = [];

  Color selectedColor = Colors.black;

  String _selectedTool = "pen";

  List<Color> colors = [
    Colors.black,
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.blue,
  ];

  ui.Image? _cachedImage; // The "Screenshot" of all previous drawings

  Future<void> _saveToCache() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final size = MediaQuery.of(context).size;

    // 1. Draw the existing cache first (if it exists)
    if (_cachedImage != null) {
      canvas.drawImage(_cachedImage!, Offset.zero, Paint());
    }

    // 2. Draw the VERY LAST stroke added to the list
    if (draws.isNotEmpty) {
      final lastDraw = draws.last;
      _drawStroke(canvas, lastDraw); // Helper method (see below)
    }

    // 3. Convert to Image and update state
    final picture = recorder.endRecording();
    final img = await picture.toImage(size.width.toInt(), size.height.toInt());

    setState(() {
      _cachedImage = img;
      // Optional: Clear the list to save RAM, as it's now in the image
      // draws.clear();
    });
  }

  void _drawStroke(Canvas canvas, Map<String, dynamic> draw) {
    final List<Offset> points = draw['stroke'];
    if (points.isEmpty) return;

    final isEraser = draw['mode'] == 'eraser';

    // Create a Path object
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = isEraser ? 30.0 : 2.0
      ..blendMode = isEraser ? BlendMode.clear : BlendMode.srcOver
      ..color = isEraser ? const Color(0x00000000) : draw['color'];

    // Drawing the path is a single engine call
    canvas.drawPath(path, paint);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onPanStart: (details) {
            currentStroke = [details.localPosition];
            if (_selectedTool == 'pen') {
              setState(
                () => draws.add({
                  'stroke': currentStroke,
                  'color': selectedColor,
                }),
              );
            } else if (_selectedTool == 'eraser') {}
          },
          onPanUpdate: (details) {
            if (_selectedTool == 'pen') {
              setState(() => currentStroke.add(details.localPosition));
            } else if (_selectedTool == 'eraser') {
              setState(() {
                for (var draw in draws) {
                  final stroke = draw['stroke'] as List<Offset>;
                  // If the touch point is within 10 pixels of a stroke point, delete it
                  stroke.removeWhere(
                    (point) => (point - details.localPosition).distance < 10.0,
                  );
                }
                // Clean up empty strokes so they don't clog memory
                draws.removeWhere((d) => (d['stroke'] as List<Offset>).isEmpty);
              });
            }
          },
          onPanEnd: (details) {
            // Stroke is finished, add it to the 'permanent' record
            setState(() {
              draws.add({
                'stroke': List<Offset>.from(currentStroke),
                'color': selectedColor,
                'mode': _selectedTool,
              });
              currentStroke = [];
            });

            // Flatten the drawing into the background image
            _saveToCache();
          },
          child: CustomPaint(
            size: Size.infinite,
            painter: MyPainter(
              draws: draws,
              currentColor: selectedColor,
              currentStroke: currentStroke,
              cachedImage: _cachedImage,
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            padding: EdgeInsets.all(12),
            margin: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              spacing: 8,
              children: [
                RgbPlaneButton(
                  onTap: () {
                    setState(() {
                      _selectedTool = "colors";
                    });
                  },
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedTool = "pen";
                    });
                  },
                  child: Container(
                    height: 30,
                    width: 30,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _selectedTool == "pen"
                            ? Colors.black.withAlpha(100)
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Icon(Icons.edit, color: selectedColor, size: 20),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedTool = "eraser";
                    });
                  },
                  child: Container(
                    height: 30,
                    width: 30,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _selectedTool == "eraser"
                            ? Colors.black.withAlpha(100)
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Icon(Icons.remove, color: Colors.black, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ),
        // color selection UI
        if (_selectedTool == "colors")
          Positioned(
            bottom: 60,
            child: Container(
              padding: EdgeInsets.all(12),
              margin: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
              ),

              child: Wrap(
                direction: Axis.vertical,
                spacing: 6,
                children: colors.map((color) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedColor = color;
                      });
                    },
                    child: Container(
                      height: 30,
                      width: 30,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selectedColor == color
                              ? Colors.black.withAlpha(100)
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
      ],
    );
  }
}

class MyPainter extends CustomPainter {
  final ui.Image? cachedImage;
  final List<Offset> currentStroke;
  final Color currentColor;
  final List<Map<String, dynamic>> draws; // Still needed for the "live" stroke

  MyPainter({
    this.cachedImage,
    required this.currentStroke,
    required this.currentColor,
    required this.draws,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw all history in 1 pass (O(1) complexity!)
    if (cachedImage != null) {
      canvas.drawImage(cachedImage!, Offset.zero, Paint());
    }

    // 2. Draw the stroke currently being moved by the finger
    if (currentStroke.isNotEmpty) {
      final paint = Paint()
        ..color = currentColor
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;

      for (int i = 0; i < currentStroke.length - 1; i++) {
        canvas.drawLine(currentStroke[i], currentStroke[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(MyPainter oldDelegate) => true;
}
