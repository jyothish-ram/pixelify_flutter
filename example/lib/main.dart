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
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: components.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final item = components[index];
          return ListTile(
            tileColor: const Color(0xFF2A2D3A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
              side: const BorderSide(color: Color(0xFF3D4155), width: 2),
            ),
            title: Text(
              item.name,
              style: GoogleFonts.pressStart2p(
                fontSize: 10,
                color: Colors.white,
              ),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.cyanAccent),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => item.page),
            ),
          );
        },
      ),
    );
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

class PixelButtonPage extends StatelessWidget {
  const PixelButtonPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pixelFont = GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white);
    return ComponentDemoPage(
      title: 'PixelButton',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          PixelButton(
            label: 'DEFAULT',
            textStyle: pixelFont,
            onPressed: () {},
          ),
          PixelButton(
            label: 'CYAN OUTLINE',
            textStyle: pixelFont,
            onPressed: () {},
            borderDark: Colors.cyanAccent,
          ),
          PixelButton(
            label: 'GREEN BUTTON',
            textStyle: pixelFont,
            onPressed: () {},
            borderDark: Colors.greenAccent,
            color: const Color(0xFF1A3A2A),
            hoverColor: const Color(0xFF2A4A3A),
            pressedColor: const Color(0xFF0A2A1A),
          ),
          PixelButton(
            label: 'RED BUTTON',
            textStyle: pixelFont,
            onPressed: () {},
            borderDark: Colors.redAccent,
            color: const Color(0xFF3A1A1A),
            hoverColor: const Color(0xFF4A2A2A),
            pressedColor: const Color(0xFF2A0A0A),
          ),
          PixelButton(
            label: 'DISABLED',
            textStyle: pixelFont,
            enabled: false,
          ),
          PixelButton(
            label: 'WITH GLOW',
            textStyle: pixelFont,
            onPressed: () {},
            enableGlowAnimation: true,
            borderDark: Colors.purpleAccent,
          ),
          PixelButton(
            label: 'WITH SCANLINES',
            textStyle: pixelFont,
            onPressed: () {},
            enableScanlineAnimation: true,
            borderDark: Colors.amber,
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

class PixelPanelPage extends StatelessWidget {
  const PixelPanelPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pixelFont = GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white);
    return ComponentDemoPage(
      title: 'PixelPanel',
      child: Wrap(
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
        ],
      ),
    );
  }
}

class PixelNotificationCardPage extends StatelessWidget {
  const PixelNotificationCardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ComponentDemoPage(
      title: 'PixelNotificationCard',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          PixelNotificationCard(
            title: 'John Doe',
            action: 'Liked your post',
            avatar: const PixelAvatar(),
            titleStyle: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white),
            actionStyle: GoogleFonts.pressStart2p(fontSize: 7, color: const Color(0xFF8A8E9E)),
            onTap: () {},
          ),
          PixelNotificationCard(
            title: 'Jane Smith',
            action: 'Commented',
            avatar: const PixelAvatar(backgroundColor: Color(0xFF4A4E65)),
            titleStyle: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white),
            actionStyle: GoogleFonts.pressStart2p(fontSize: 7, color: const Color(0xFF8A8E9E)),
            onTap: () {},
          ),
          PixelNotificationCard(
            title: 'Alex Johnson',
            action: 'Followed you',
            avatar: const PixelAvatar(backgroundColor: Color(0xFF3D5A80)),
            titleStyle: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white),
            actionStyle: GoogleFonts.pressStart2p(fontSize: 7, color: const Color(0xFF8A8E9E)),
            showScanlines: true,
            onTap: () {},
          ),
          PixelNotificationCard(
            title: 'Sara Wilson',
            action: 'Shared a post',
            avatar: const PixelAvatar(backgroundColor: Color(0xFF5A3D80)),
            titleStyle: GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white),
            actionStyle: GoogleFonts.pressStart2p(fontSize: 7, color: const Color(0xFF8A8E9E)),
            width: 320,
            onTap: () {},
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
