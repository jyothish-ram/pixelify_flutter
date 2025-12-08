## 0.0.2

### New Widgets
* **PixelBottomBar** - Navigation bar with pixel-art stepped corners
  - Stepped corner styling with customizable pixel size
  - Badge support for notification indicators
  - Blur effect for translucent backgrounds
  - Two indicator styles: `underline` (default) and `highlight`
  - Customizable active indicator color (defaults to red)

* **PixelSteppedPanel** - Panel with toggleable stepped corners
  - `useSteppedCorners` toggle between pixel-art and smooth rounded corners
  - Customizable shadow, border, and background colors
  - Pixel-perfect stepped corner rendering via CustomPainter

* **PixelPillPanel** - Pill-shaped panel with multi-step staircase corners
  - Configurable `cornerSteps` for rounder or sharper corners
  - Same toggle support as PixelSteppedPanel

* **PixelInsetPanel** - Inset panel with 3D bevel effect
  - "Pressed in" appearance with inner shadows
  - Auto-calculated highlight/shadow colors
  - Classic retro game UI style

* **PixelHamburgerIcon** - Animated hamburger menu icon
  - Smooth animation between open/closed states
  - Pixel-perfect line rendering

### Enhancements
* **PixelButton** - Added `pill` style option for rounded pill-shaped buttons
* **PixelBottomBar** - Default indicator style changed to `underline` with red color

### Documentation
* Added comprehensive dartdoc comments for pub.dev documentation
* Updated README with new widget examples
* Added code examples for all new components

## 0.0.1

* Initial release
* Core pixel widgets: PixelButton, PixelText, PixelPanel, PixelSlider, PixelToggle, PixelProgressBar
* Visual effects: Pixelate, Bloom, Scanline, Glitch, Noise
* Animations: Fade, Flicker, Jitter, Wave
* PixelTheme for global styling
* Audio integration support
