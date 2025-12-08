import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pixelify_flutter/pixelify_flutter.dart';

void main() {
  runApp(const PixelifyExampleApp());
}

class PixelifyExampleApp extends StatelessWidget {
  const PixelifyExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return PixelTheme(
      accentColor: Colors.cyanAccent,
      child: MaterialApp(
        title: 'Pixelify Flutter Demo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: const Color(0xFF1A1C24),
          // Fallback text theme in case Google Fonts fail
          textTheme: ThemeData.dark().textTheme.apply(
            fontFamily: 'monospace',
          ),
        ),
        home: const ComponentListPage(),
      ),
    );
  }
}

/// List of all component demos with individual pages
class ComponentListPage extends StatelessWidget {
  const ComponentListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final components = [
      ComponentItem('PixelButton', const PixelButtonPage()),
      ComponentItem('PixelText', const PixelTextPage()),
      ComponentItem('PixelPanel', const PixelPanelPage()),
      ComponentItem('PixelSlider', const PixelSliderPage()),
      ComponentItem('PixelToggle', const PixelTogglePage()),
      ComponentItem('PixelProgressBar', const PixelProgressBarPage()),
      ComponentItem('PixelNotificationCard', const PixelNotificationCardPage()),
      ComponentItem('FadeAnimation', const FadeAnimationPage()),
      ComponentItem('FlickerAnimation', const FlickerAnimationPage()),
      ComponentItem('JitterAnimation', const JitterAnimationPage()),
      ComponentItem('WaveAnimation', const WaveAnimationPage()),
      ComponentItem('GlitchEffect', const GlitchEffectPage()),
      ComponentItem('NoiseEffect', const NoiseEffectPage()),
      ComponentItem('PixelBottomBar', const PixelBottomBarPage()),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A2D3A),
        title: Text(
          'PIXELIFY COMPONENTS',
          style: GoogleFonts.pressStart2p(
            fontSize: 12,
            color: Colors.cyanAccent,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Grit background
          Positioned.fill(
            child: PixelPanel(
              width: double.infinity,
              height: double.infinity,
              style: PixelPanelStyle.grit,
              borderThickness: 0,
              child: const SizedBox.expand(),
            ),
          ),
          // List content
          ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: components.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = components[index];
              return _PixelListTile(
                title: item.name,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => item.page),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Pixel-perfect stepped corner list tile
class _PixelListTile extends StatefulWidget {
  final String title;
  final VoidCallback? onTap;

  const _PixelListTile({
    required this.title,
    this.onTap,
  });

  @override
  State<_PixelListTile> createState() => _PixelListTileState();
}

class _PixelListTileState extends State<_PixelListTile> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap?.call();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: CustomPaint(
          painter: _PixelTilePainter(
            backgroundColor: _isPressed
                ? const Color(0xFF1A1C24)
                : _isHovered
                    ? const Color(0xFF353848)
                    : const Color(0xFF2A2D3A),
            borderColor: const Color(0xFF3D4155),
            highlightColor: const Color(0xFF4A4E65),
            shadowColor: const Color(0xFF1A1C24),
            pixelSize: 2.0,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: GoogleFonts.pressStart2p(
                      fontSize: 10,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.cyanAccent, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pixel-perfect stepped corner painter for list tiles
class _PixelTilePainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderColor;
  final Color highlightColor;
  final Color shadowColor;
  final double pixelSize;

  _PixelTilePainter({
    required this.backgroundColor,
    required this.borderColor,
    required this.highlightColor,
    required this.shadowColor,
    required this.pixelSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double p = pixelSize;
    final double w = size.width;
    final double h = size.height;

    void drawPixel(double x, double y, Color color) {
      canvas.drawRect(
        Rect.fromLTWH(x, y, p, p),
        Paint()..color = color,
      );
    }

    void drawHLine(double x1, double x2, double y, Color color) {
      canvas.drawRect(
        Rect.fromLTWH(x1, y, x2 - x1, p),
        Paint()..color = color,
      );
    }

    void drawVLine(double x, double y1, double y2, Color color) {
      canvas.drawRect(
        Rect.fromLTWH(x, y1, p, y2 - y1),
        Paint()..color = color,
      );
    }

    // === BORDER 1: Outer border with stepped corners ===
    drawHLine(p * 2, w - p * 2, 0, borderColor);
    drawHLine(p * 2, w - p * 2, h - p, borderColor);
    drawVLine(0, p * 2, h - p * 2, borderColor);
    drawVLine(w - p, p * 2, h - p * 2, borderColor);

    // Corner pixels for stepped effect
    drawPixel(p, p, borderColor);
    drawPixel(w - p * 2, p, borderColor);
    drawPixel(p, h - p * 2, borderColor);
    drawPixel(w - p * 2, h - p * 2, borderColor);

    // === BORDER 2: Inner border with 3D bevel ===
    drawHLine(p * 2, w - p * 2, p, highlightColor);
    drawVLine(p, p * 2, h - p * 2, highlightColor);
    drawHLine(p * 2, w - p * 2, h - p * 2, shadowColor);
    drawVLine(w - p * 2, p * 2, h - p * 2, shadowColor);

    // Inner corner pixels for bevel
    drawPixel(p, p, highlightColor);
    drawPixel(w - p * 2, p, highlightColor);
    drawPixel(p, h - p * 2, shadowColor);
    drawPixel(w - p * 2, h - p * 2, shadowColor);

    // === Background fill ===
    final bgPaint = Paint()..color = backgroundColor;
    canvas.drawRect(
      Rect.fromLTWH(p * 2, p * 2, w - p * 4, h - p * 4),
      bgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PixelTilePainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.pixelSize != pixelSize;
  }
}

class ComponentItem {
  final String name;
  final Widget page;
  ComponentItem(this.name, this.page);
}

/// Base page template for component demos
class ComponentDemoPage extends StatelessWidget {
  final String title;
  final Widget child;

  const ComponentDemoPage({
    super.key,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A2D3A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.cyanAccent),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          title,
          style: GoogleFonts.pressStart2p(
            fontSize: 10,
            color: Colors.cyanAccent,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.cyanAccent),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}

// ============== Individual Component Pages ==============

class PixelButtonPage extends StatefulWidget {
  const PixelButtonPage({super.key});

  @override
  State<PixelButtonPage> createState() => _PixelButtonPageState();
}

class _PixelButtonPageState extends State<PixelButtonPage> {
  bool _useSteppedCorners = true;

  @override
  Widget build(BuildContext context) {
    final pixelFont = GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white);
    return ComponentDemoPage(
      title: 'PixelButton',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('STEPPED CORNERS:', style: pixelFont),
              const SizedBox(width: 16),
              PixelToggle(
                value: _useSteppedCorners,
                onChanged: (v) => setState(() => _useSteppedCorners = v),
                onColor: Colors.cyanAccent,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              PixelButton(
                label: 'DEFAULT',
                textStyle: pixelFont,
                onPressed: () {},
                useSteppedCorners: _useSteppedCorners,
              ),
              PixelButton(
                label: 'CYAN OUTLINE',
                textStyle: pixelFont,
                onPressed: () {},
                borderDark: Colors.cyanAccent,
                useSteppedCorners: _useSteppedCorners,
              ),
              PixelButton(
                label: 'GREEN BUTTON',
                textStyle: pixelFont,
                onPressed: () {},
                borderDark: Colors.greenAccent,
                color: const Color(0xFF1A3A2A),
                hoverColor: const Color(0xFF2A4A3A),
                pressedColor: const Color(0xFF0A2A1A),
                useSteppedCorners: _useSteppedCorners,
              ),
              PixelButton(
                label: 'RED BUTTON',
                textStyle: pixelFont,
                onPressed: () {},
                borderDark: Colors.redAccent,
                color: const Color(0xFF3A1A1A),
                hoverColor: const Color(0xFF4A2A2A),
                pressedColor: const Color(0xFF2A0A0A),
                useSteppedCorners: _useSteppedCorners,
              ),
              PixelButton(
                label: 'DISABLED',
                textStyle: pixelFont,
                enabled: false,
                useSteppedCorners: _useSteppedCorners,
              ),
              PixelButton(
                label: 'WITH GLOW',
                textStyle: pixelFont,
                onPressed: () {},
                enableGlowAnimation: true,
                borderDark: Colors.purpleAccent,
                glowColor: Colors.purpleAccent,
                useSteppedCorners: _useSteppedCorners,
              ),
              PixelButton(
                label: 'WITH SCANLINES',
                textStyle: pixelFont,
                onPressed: () {},
                enableScanlineAnimation: true,
                borderDark: Colors.amber,
                useSteppedCorners: _useSteppedCorners,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PixelTextPage extends StatelessWidget {
  const PixelTextPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ComponentDemoPage(
      title: 'PixelText',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelText(
            text: 'NORMAL TEXT',
            style: GoogleFonts.pressStart2p(fontSize: 12, color: Colors.white),
          ),
          const SizedBox(height: 24),
          PixelText(
            text: 'FLICKER EFFECT',
            style: GoogleFonts.pressStart2p(fontSize: 12, color: Colors.cyanAccent),
            effect: PixelTextEffect.flicker,
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 30,
            child: PixelText(
              text: 'GLITCH EFFECT',
              style: GoogleFonts.pressStart2p(fontSize: 12, color: Colors.greenAccent),
              effect: PixelTextEffect.glitch,
              effectDuration: const Duration(milliseconds: 150),
            ),
          ),
          const SizedBox(height: 24),
          PixelText(
            text: 'SCANLINE EFFECT',
            style: GoogleFonts.pressStart2p(fontSize: 12, color: Colors.purpleAccent),
            effect: PixelTextEffect.scanline,
          ),
          const SizedBox(height: 24),
          PixelText(
            text: 'PALETTE COLORS',
            style: GoogleFonts.pressStart2p(fontSize: 12),
            enablePaletteColors: true,
            palette: const [
              Colors.red,
              Colors.orange,
              Colors.yellow,
              Colors.green,
              Colors.blue,
              Colors.purple,
            ],
          ),
          const SizedBox(height: 32),
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),
          Text('TYPEWRITER EFFECT', style: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white54)),
          const SizedBox(height: 16),
          PixelText(
            text: 'TYPING CHARACTER BY CHARACTER...',
            style: GoogleFonts.pressStart2p(fontSize: 12, color: Colors.amber),
            effect: PixelTextEffect.typewriter,
            typewriterCharDelay: const Duration(milliseconds: 80),
            typewriterCursor: '▌',
          ),
          const SizedBox(height: 24),
          PixelText(
            text: 'TAP TO SKIP ANIMATION',
            style: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.lightGreenAccent),
            effect: PixelTextEffect.typewriter,
            typewriterCharDelay: const Duration(milliseconds: 100),
            typewriterCursor: '_',
          ),
        ],
      ),
    );
  }
}

class PixelPanelPage extends StatefulWidget {
  const PixelPanelPage({super.key});

  @override
  State<PixelPanelPage> createState() => _PixelPanelPageState();
}

class _PixelPanelPageState extends State<PixelPanelPage> {
  bool _showImageInCRT = true;

  @override
  Widget build(BuildContext context) {
    final pixelFont = GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white);
    return ComponentDemoPage(
      title: 'PixelPanel',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PANEL STYLES', style: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white54)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              PixelPanel(
                width: 180,
                height: 100,
                style: PixelPanelStyle.pixelOutline,
                borderColor: Colors.cyanAccent,
                child: Center(
                  child: Text('PIXEL\nOUTLINE', style: pixelFont, textAlign: TextAlign.center),
                ),
              ),
              PixelPanel(
                width: 180,
                height: 100,
                style: PixelPanelStyle.glowingBorder,
                borderColor: Colors.greenAccent,
                child: Center(
                  child: Text('GLOWING\nBORDER', style: pixelFont, textAlign: TextAlign.center),
                ),
              ),
              PixelPanel(
                width: 180,
                height: 100,
                style: PixelPanelStyle.oldScreenCRT,
                borderColor: Colors.amber,
                child: Center(
                  child: Text(
                    'OLD CRT\nSCREEN',
                    style: pixelFont.copyWith(color: Colors.amber),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              PixelPanel(
                width: 180,
                height: 100,
                style: PixelPanelStyle.paperGrain,
                child: Center(
                  child: Text(
                    'PAPER\nGRAIN',
                    style: pixelFont.copyWith(color: Colors.black87),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),
          Text('CRT SCREEN WITH IMAGE', style: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white54)),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('SHOW IMAGE:', style: pixelFont),
              const SizedBox(width: 16),
              PixelToggle(
                value: _showImageInCRT,
                onChanged: (v) => setState(() => _showImageInCRT = v),
                onColor: Colors.amber,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Image without CRT overlay
              Column(
                children: [
                  Container(
                    width: 160,
                    height: 140,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.amber, width: 2),
                    ),
                    child: ClipRRect(
                      child: Image.asset(
                        'assets/landscape.jpeg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('WITHOUT CRT', style: pixelFont.copyWith(fontSize: 8)),
                ],
              ),
              const SizedBox(width: 24),
              // Image with CRT overlay
              Column(
                children: [
                  Container(
                    width: 160,
                    height: 140,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.cyanAccent, width: 2),
                    ),
                    child: Stack(
                      children: [
                        // Base image
                        Positioned.fill(
                          child: Image.asset(
                            'assets/landscape.jpeg',
                            fit: BoxFit.cover,
                          ),
                        ),
                        // Animated CRT overlay with fuzzy noise during transition
                        Positioned.fill(
                          child: AnimatedCRTOverlay(
                            visible: _showImageInCRT,
                            duration: const Duration(milliseconds: 600),
                            scanlineOpacity: 0.25,
                            scanlineSpacing: 3.0,
                            noiseIntensity: 0.08,
                            noisePixelSize: 3.0,
                            noiseAnimationFps: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('WITH CRT', style: pixelFont.copyWith(fontSize: 8)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PixelSliderPage extends StatefulWidget {
  const PixelSliderPage({super.key});

  @override
  State<PixelSliderPage> createState() => _PixelSliderPageState();
}

class _PixelSliderPageState extends State<PixelSliderPage> {
  double _value1 = 0.5;
  double _value2 = 0.3;
  double _value3 = 0.7;
  double _value4 = 0.6;
  double _value5 = 0.4;
  double _valueV1 = 0.7;
  double _valueV2 = 0.5;
  double _valueV3 = 0.3;

  @override
  Widget build(BuildContext context) {
    final pixelFont = GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white);
    return ComponentDemoPage(
      title: 'PixelSlider',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('DEFAULT: ${(_value1 * 100).toInt()}%', style: pixelFont),
          const SizedBox(height: 8),
          SizedBox(
            width: 300,
            child: PixelSlider(
              value: _value1,
              onChanged: (v) => setState(() => _value1 = v),
              divisions: 10,
            ),
          ),
          const SizedBox(height: 24),
          Text('CYAN: ${(_value2 * 100).toInt()}%', style: pixelFont),
          const SizedBox(height: 8),
          SizedBox(
            width: 300,
            child: PixelSlider(
              value: _value2,
              onChanged: (v) => setState(() => _value2 = v),
              activeColor: Colors.cyanAccent,
              inactiveColor: const Color(0xFF3D4155),
            ),
          ),
          const SizedBox(height: 24),
          Text('GREEN: ${(_value3 * 100).toInt()}%', style: pixelFont),
          const SizedBox(height: 8),
          SizedBox(
            width: 300,
            child: PixelSlider(
              value: _value3,
              onChanged: (v) => setState(() => _value3 = v),
              activeColor: Colors.greenAccent,
              inactiveColor: const Color(0xFF3D4155),
            ),
          ),
          const SizedBox(height: 32),
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),
          Text('PIXEL BORDER SLIDER', style: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white54)),
          const SizedBox(height: 16),
          Text('CYAN BORDER: ${(_value4 * 100).toInt()}%', style: pixelFont),
          const SizedBox(height: 8),
          SizedBox(
            width: 300,
            child: PixelBorderSlider(
              value: _value4,
              onChanged: (v) => setState(() => _value4 = v),
              activeColor: Colors.cyanAccent,
              borderColor: Colors.cyanAccent,
              divisions: 10,
            ),
          ),
          const SizedBox(height: 24),
          Text('PURPLE BORDER: ${(_value5 * 100).toInt()}%', style: pixelFont),
          const SizedBox(height: 8),
          SizedBox(
            width: 300,
            child: PixelBorderSlider(
              value: _value5,
              onChanged: (v) => setState(() => _value5 = v),
              activeColor: Colors.purpleAccent,
              borderColor: Colors.purpleAccent,
            ),
          ),
          const SizedBox(height: 32),
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),
          Text('VERTICAL SLIDERS', style: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white54)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  SizedBox(
                    height: 150,
                    child: PixelVerticalSlider(
                      value: _valueV1,
                      onChanged: (v) => setState(() => _valueV1 = v),
                      activeColor: Colors.cyanAccent,
                      borderColor: Colors.cyanAccent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('${(_valueV1 * 100).toInt()}%', style: pixelFont),
                ],
              ),
              Column(
                children: [
                  SizedBox(
                    height: 150,
                    child: PixelVerticalSlider(
                      value: _valueV2,
                      onChanged: (v) => setState(() => _valueV2 = v),
                      activeColor: Colors.greenAccent,
                      borderColor: Colors.greenAccent,
                      divisions: 5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('${(_valueV2 * 100).toInt()}%', style: pixelFont),
                ],
              ),
              Column(
                children: [
                  SizedBox(
                    height: 150,
                    child: PixelVerticalSlider(
                      value: _valueV3,
                      onChanged: (v) => setState(() => _valueV3 = v),
                      activeColor: Colors.purpleAccent,
                      borderColor: Colors.purpleAccent,
                      width: 32,
                      pixelSize: 3.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('${(_valueV3 * 100).toInt()}%', style: pixelFont),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PixelTogglePage extends StatefulWidget {
  const PixelTogglePage({super.key});

  @override
  State<PixelTogglePage> createState() => _PixelTogglePageState();
}

class _PixelTogglePageState extends State<PixelTogglePage> {
  bool _value1 = true;
  bool _value2 = false;
  bool _value3 = true;
  bool _value4 = true;

  @override
  Widget build(BuildContext context) {
    final pixelFont = GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white);
    return ComponentDemoPage(
      title: 'PixelToggle',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('DEFAULT:', style: pixelFont),
              const SizedBox(width: 16),
              PixelToggle(
                value: _value1,
                onChanged: (v) => setState(() => _value1 = v),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text('GREEN:', style: pixelFont),
              const SizedBox(width: 16),
              PixelToggle(
                value: _value2,
                onChanged: (v) => setState(() => _value2 = v),
                onColor: Colors.greenAccent,
                offColor: const Color(0xFF3D4155),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text('BLINKING:', style: pixelFont),
              const SizedBox(width: 16),
              PixelToggle(
                value: _value3,
                onChanged: (v) => setState(() => _value3 = v),
                blinking: true,
                onColor: Colors.cyanAccent,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text('FLIP ANIM:', style: pixelFont),
              const SizedBox(width: 16),
              PixelToggle(
                value: _value4,
                onChanged: (v) => setState(() => _value4 = v),
                flipAnimation: true,
                onColor: Colors.purpleAccent,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PixelProgressBarPage extends StatefulWidget {
  const PixelProgressBarPage({super.key});

  @override
  State<PixelProgressBarPage> createState() => _PixelProgressBarPageState();
}

class _PixelProgressBarPageState extends State<PixelProgressBarPage> {
  double _progress = 0.7;

  @override
  Widget build(BuildContext context) {
    final pixelFont = GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white);
    return ComponentDemoPage(
      title: 'PixelProgressBar',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SEGMENTED', style: pixelFont),
          const SizedBox(height: 8),
          PixelProgressBar(
            progress: _progress,
            style: PixelProgressBarStyle.segmented,
            segments: 15,
            fillColor: Colors.cyanAccent,
            backgroundColor: const Color(0xFF2A2D3A),
            showGlow: true,
          ),
          const SizedBox(height: 24),
          Text('SMOOTH', style: pixelFont),
          const SizedBox(height: 8),
          PixelProgressBar(
            progress: _progress,
            style: PixelProgressBarStyle.smooth,
            fillColor: Colors.greenAccent,
            backgroundColor: const Color(0xFF2A2D3A),
            showScanlines: true,
          ),
          const SizedBox(height: 24),
          Text('ICON FILLED', style: pixelFont),
          const SizedBox(height: 8),
          PixelProgressBar(
            progress: _progress,
            style: PixelProgressBarStyle.iconFilled,
            fillColor: Colors.purpleAccent,
            backgroundColor: const Color(0xFF2A2D3A),
            icon: const Icon(Icons.star, color: Colors.yellowAccent, size: 20),
            iconSize: 20,
            height: 24,
            showGlow: true,
          ),
          const SizedBox(height: 24),
          Text('PROGRESS: ${(_progress * 100).toInt()}%', style: pixelFont),
          const SizedBox(height: 8),
          SizedBox(
            width: 300,
            child: PixelSlider(
              value: _progress,
              onChanged: (v) => setState(() => _progress = v),
              activeColor: Colors.cyanAccent,
            ),
          ),
          const SizedBox(height: 32),
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),
          Text('VERTICAL PROGRESS BARS', style: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white54)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  PixelVerticalProgressBar(
                    progress: _progress,
                    fillColor: Colors.cyanAccent,
                    borderColor: Colors.cyanAccent,
                    height: 120,
                  ),
                  const SizedBox(height: 8),
                  Text('CYAN', style: pixelFont.copyWith(fontSize: 8)),
                ],
              ),
              Column(
                children: [
                  PixelVerticalProgressBar(
                    progress: _progress,
                    fillColor: Colors.greenAccent,
                    borderColor: Colors.greenAccent,
                    height: 120,
                    segments: 5,
                  ),
                  const SizedBox(height: 8),
                  Text('SEGMENTED', style: pixelFont.copyWith(fontSize: 8)),
                ],
              ),
              Column(
                children: [
                  PixelVerticalProgressBar(
                    progress: _progress,
                    fillColor: Colors.purpleAccent,
                    borderColor: Colors.purpleAccent,
                    height: 120,
                    showGlow: true,
                  ),
                  const SizedBox(height: 8),
                  Text('GLOW', style: pixelFont.copyWith(fontSize: 8)),
                ],
              ),
              Column(
                children: [
                  PixelVerticalProgressBar(
                    progress: _progress,
                    fillColor: Colors.amber,
                    borderColor: Colors.amber,
                    height: 120,
                    width: 32,
                    pixelSize: 3.0,
                  ),
                  const SizedBox(height: 8),
                  Text('WIDE', style: pixelFont.copyWith(fontSize: 8)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PixelNotificationCardPage extends StatefulWidget {
  const PixelNotificationCardPage({super.key});

  @override
  State<PixelNotificationCardPage> createState() => _PixelNotificationCardPageState();
}

class _PixelNotificationCardPageState extends State<PixelNotificationCardPage> {
  bool _useSteppedBorder = false;

  @override
  Widget build(BuildContext context) {
    final pixelFont = GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white);
    return ComponentDemoPage(
      title: 'PixelNotificationCard',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('STEPPED BORDER:', style: pixelFont),
              const SizedBox(width: 16),
              PixelToggle(
                value: _useSteppedBorder,
                onChanged: (v) => setState(() => _useSteppedBorder = v),
                onColor: Colors.cyanAccent,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              PixelNotificationCard(
                title: 'John Doe',
                action: 'Liked your post',
                avatar: const PixelAvatar(),
                titleStyle: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white),
                actionStyle: GoogleFonts.pressStart2p(fontSize: 7, color: const Color(0xFF8A8E9E)),
                useSteppedBorder: _useSteppedBorder,
                borderColor: Colors.cyanAccent,
                onTap: () {},
              ),
              PixelNotificationCard(
                title: 'Jane Smith',
                action: 'Commented',
                avatar: const PixelAvatar(backgroundColor: Color(0xFF4A4E65)),
                titleStyle: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white),
                actionStyle: GoogleFonts.pressStart2p(fontSize: 7, color: const Color(0xFF8A8E9E)),
                useSteppedBorder: _useSteppedBorder,
                borderColor: Colors.greenAccent,
                onTap: () {},
              ),
              PixelNotificationCard(
                title: 'Alex Johnson',
                action: 'Followed you',
                avatar: const PixelAvatar(backgroundColor: Color(0xFF3D5A80)),
                titleStyle: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white),
                actionStyle: GoogleFonts.pressStart2p(fontSize: 7, color: const Color(0xFF8A8E9E)),
                showScanlines: true,
                useSteppedBorder: _useSteppedBorder,
                borderColor: Colors.purpleAccent,
                onTap: () {},
              ),
              PixelNotificationCard(
                title: 'Sara Wilson',
                action: 'Shared a post',
                avatar: const PixelAvatar(backgroundColor: Color(0xFF5A3D80)),
                titleStyle: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white),
                actionStyle: GoogleFonts.pressStart2p(fontSize: 7, color: const Color(0xFF8A8E9E)),
                width: 320,
                useSteppedBorder: _useSteppedBorder,
                borderColor: Colors.amber,
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FadeAnimationPage extends StatelessWidget {
  const FadeAnimationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ComponentDemoPage(
      title: 'FadeAnimation',
      child: Column(
        children: [
          FadeAnimation(
            duration: const Duration(milliseconds: 1500),
            child: Container(
              width: 150,
              height: 150,
              color: Colors.cyanAccent,
              child: Center(
                child: Text(
                  'FADE',
                  style: GoogleFonts.pressStart2p(fontSize: 12, color: Colors.black),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Looping fade animation',
            style: GoogleFonts.pressStart2p(fontSize: 8, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class FlickerAnimationPage extends StatelessWidget {
  const FlickerAnimationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ComponentDemoPage(
      title: 'FlickerAnimation',
      child: Column(
        children: [
          FlickerAnimation(
            duration: const Duration(milliseconds: 300),
            minOpacity: 0.5,
            child: Container(
              width: 150,
              height: 150,
              color: Colors.greenAccent,
              child: Center(
                child: Text(
                  'FLICKER',
                  style: GoogleFonts.pressStart2p(fontSize: 12, color: Colors.black),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Random opacity flickering',
            style: GoogleFonts.pressStart2p(fontSize: 8, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class JitterAnimationPage extends StatelessWidget {
  const JitterAnimationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ComponentDemoPage(
      title: 'JitterAnimation',
      child: Column(
        children: [
          JitterAnimation(
            strengthX: 3,
            strengthY: 3,
            duration: const Duration(milliseconds: 100),
            child: Container(
              width: 150,
              height: 150,
              color: Colors.redAccent,
              child: Center(
                child: Text(
                  'JITTER',
                  style: GoogleFonts.pressStart2p(fontSize: 12, color: Colors.white),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Random position shaking',
            style: GoogleFonts.pressStart2p(fontSize: 8, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class WaveAnimationPage extends StatelessWidget {
  const WaveAnimationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pixelFont = GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white);
    return ComponentDemoPage(
      title: 'WaveAnimation',
      child: Column(
        children: [
          Text('VERTICAL', style: pixelFont),
          const SizedBox(height: 8),
          WaveAnimation(
            amplitude: 8,
            frequency: 2,
            direction: WaveDirection.vertical,
            child: Container(
              width: 100,
              height: 100,
              color: Colors.purpleAccent,
              child: Center(
                child: Text(
                  'WAVE',
                  style: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text('HORIZONTAL', style: pixelFont),
          const SizedBox(height: 8),
          WaveAnimation(
            amplitude: 8,
            frequency: 2,
            direction: WaveDirection.horizontal,
            child: Container(
              width: 100,
              height: 100,
              color: Colors.orangeAccent,
              child: Center(
                child: Text(
                  'WAVE',
                  style: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.black),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text('DIAGONAL', style: pixelFont),
          const SizedBox(height: 8),
          WaveAnimation(
            amplitude: 8,
            frequency: 2,
            direction: WaveDirection.diagonal,
            child: Container(
              width: 100,
              height: 100,
              color: Colors.tealAccent,
              child: Center(
                child: Text(
                  'WAVE',
                  style: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.black),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GlitchEffectPage extends StatelessWidget {
  const GlitchEffectPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ComponentDemoPage(
      title: 'GlitchEffect',
      child: Column(
        children: [
          GlitchEffect(
            intensity: 0.5,
            frequency: const Duration(milliseconds: 200),
            child: Container(
              width: 200,
              height: 200,
              color: Colors.cyan,
              child: Center(
                child: Text(
                  'GLITCH',
                  style: GoogleFonts.pressStart2p(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Color split glitch effect',
            style: GoogleFonts.pressStart2p(fontSize: 8, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class NoiseEffectPage extends StatelessWidget {
  const NoiseEffectPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ComponentDemoPage(
      title: 'NoiseEffect',
      child: Column(
        children: [
          SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              children: [
                Container(
                  color: Colors.blue,
                  child: Center(
                    child: Text(
                      'NOISE',
                      style: GoogleFonts.pressStart2p(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
                const Positioned.fill(
                  child: NoiseEffect(
                    intensity: 0.3,
                    animate: true,
                    color: Colors.white,
                    animationSpeed: Duration(milliseconds: 100),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Animated noise overlay',
            style: GoogleFonts.pressStart2p(fontSize: 8, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class PixelBottomBarPage extends StatefulWidget {
  const PixelBottomBarPage({super.key});

  @override
  State<PixelBottomBarPage> createState() => _PixelBottomBarPageState();
}

class _PixelBottomBarPageState extends State<PixelBottomBarPage> {
  int _currentIndex = 0;
  bool _useSteppedCorners = true;
  bool _showGlow = false;
  bool _useBlur = false;
  bool _useUnderline = false;

  @override
  Widget build(BuildContext context) {
    final pixelFont = GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A2D3A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.cyanAccent),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'PixelBottomBar',
          style: GoogleFonts.pressStart2p(
            fontSize: 10,
            color: Colors.cyanAccent,
          ),
        ),
      ),
      body: Stack(
        children: [
          // Background gradient for blur effect demo
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF1A1D2E),
                  Color(0xFF2D3250),
                  Color(0xFF424769),
                ],
              ),
            ),
          ),
          // Content area
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('STEPPED CORNERS:', style: pixelFont),
                    const SizedBox(width: 16),
                    PixelToggle(
                      value: _useSteppedCorners,
                      onChanged: (v) => setState(() => _useSteppedCorners = v),
                      onColor: Colors.cyanAccent,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text('ACTIVE GLOW:', style: pixelFont),
                    const SizedBox(width: 16),
                    PixelToggle(
                      value: _showGlow,
                      onChanged: (v) => setState(() => _showGlow = v),
                      onColor: Colors.cyanAccent,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text('BLUR EFFECT:', style: pixelFont),
                    const SizedBox(width: 16),
                    PixelToggle(
                      value: _useBlur,
                      onChanged: (v) => setState(() => _useBlur = v),
                      onColor: Colors.cyanAccent,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text('RED UNDERLINE:', style: pixelFont),
                    const SizedBox(width: 16),
                    PixelToggle(
                      value: _useUnderline,
                      onChanged: (v) => setState(() => _useUnderline = v),
                      onColor: Colors.redAccent,
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Text('SELECTED: ${_getPageName(_currentIndex)}', style: pixelFont),
                const SizedBox(height: 32),
                // Content based on selected tab
                Expanded(
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _buildContent(_currentIndex),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Bottom bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 24,
            child: PixelBottomBar(
              currentIndex: _currentIndex,
              icons: const [
                Icons.home_outlined,
                Icons.search,
                Icons.notifications_outlined,
                Icons.favorite_outline,
                Icons.person_outline,
              ],
              badges: const [null, null, 3, 12, null],
              onTap: (index) => setState(() => _currentIndex = index),
              useSteppedCorners: _useSteppedCorners,
              showActiveGlow: _showGlow,
              useBlur: _useBlur,
              activeIconColor: _useUnderline ? Colors.redAccent : Colors.cyanAccent,
              activeHighlightColor: const Color(0xFF3D4155),
              borderColor: const Color(0xFF4A4E65),
              indicatorStyle: _useUnderline
                  ? PixelBottomBarIndicatorStyle.underline
                  : PixelBottomBarIndicatorStyle.highlight,
              activeIndicatorColor: Colors.redAccent,
            ),
          ),
        ],
      ),
    );
  }

  String _getPageName(int index) {
    switch (index) {
      case 0:
        return 'HOME';
      case 1:
        return 'SEARCH';
      case 2:
        return 'ALERTS';
      case 3:
        return 'FAVORITES';
      case 4:
        return 'PROFILE';
      default:
        return 'UNKNOWN';
    }
  }

  Widget _buildContent(int index) {
    final pixelFont = GoogleFonts.pressStart2p(fontSize: 14, color: Colors.cyanAccent);
    return Container(
      key: ValueKey(index),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            [
              Icons.home_outlined,
              Icons.search,
              Icons.grid_view,
              Icons.favorite_outline,
              Icons.person_outline,
            ][index],
            size: 64,
            color: Colors.cyanAccent,
          ),
          const SizedBox(height: 16),
          Text(_getPageName(index), style: pixelFont),
        ],
      ),
    );
  }
}
