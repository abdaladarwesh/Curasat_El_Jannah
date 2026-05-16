---
name: Serene Devotion
colors:
  surface: '#fbf9f5'
  surface-dim: '#dbdad6'
  surface-bright: '#fbf9f5'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f5f3ef'
  surface-container: '#efeeea'
  surface-container-high: '#eae8e4'
  surface-container-highest: '#e4e2de'
  on-surface: '#1b1c1a'
  on-surface-variant: '#404944'
  inverse-surface: '#30312e'
  inverse-on-surface: '#f2f0ed'
  outline: '#717974'
  outline-variant: '#c0c8c3'
  surface-tint: '#396756'
  primary: '#001e15'
  on-primary: '#ffffff'
  primary-container: '#003527'
  on-primary-container: '#709f8c'
  inverse-primary: '#a0d1bc'
  secondary: '#735c00'
  on-secondary: '#ffffff'
  secondary-container: '#fddd7c'
  on-secondary-container: '#776005'
  tertiary: '#001e14'
  on-tertiary: '#ffffff'
  tertiary-container: '#0e3427'
  on-tertiary-container: '#779d8c'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#bcedd8'
  primary-fixed-dim: '#a0d1bc'
  on-primary-fixed: '#002117'
  on-primary-fixed-variant: '#204f3f'
  secondary-fixed: '#ffe085'
  secondary-fixed-dim: '#e3c466'
  on-secondary-fixed: '#231b00'
  on-secondary-fixed-variant: '#574500'
  tertiary-fixed: '#c3ecd8'
  tertiary-fixed-dim: '#a8cfbc'
  on-tertiary-fixed: '#002116'
  on-tertiary-fixed-variant: '#294e3f'
  background: '#fbf9f5'
  on-background: '#1b1c1a'
  surface-variant: '#e4e2de'
typography:
  display-lg:
    fontFamily: Noto Serif
    fontSize: 40px
    fontWeight: '600'
    lineHeight: 48px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Noto Serif
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
  headline-md:
    fontFamily: Noto Serif
    fontSize: 22px
    fontWeight: '500'
    lineHeight: 28px
  body-lg:
    fontFamily: IBM Plex Sans
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: IBM Plex Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-lg:
    fontFamily: IBM Plex Sans
    fontSize: 14px
    fontWeight: '500'
    lineHeight: 20px
    letterSpacing: 0.05em
  label-sm:
    fontFamily: IBM Plex Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
rounded:
  sm: 0.5rem
  DEFAULT: 1rem
  md: 1.5rem
  lg: 2rem
  xl: 3rem
  full: 9999px
spacing:
  margin: 24px
  gutter: 16px
  unit: 8px
  stack-sm: 8px
  stack-md: 16px
  stack-lg: 32px
---

## Brand & Style

This design system embodies a "Spiritual Minimalist" aesthetic tailored for the premium mobile landscape of 2026. It is designed to evoke a sense of tranquility, reverence, and modern devotion. The visual language balances the weight of tradition with the lightness of contemporary digital interfaces.

The style leverages **Glassmorphism** as its primary vehicle for depth, using frosted surfaces and soft blurs to create a breathable, ethereal atmosphere. High-end editorial typography is paired with generous whitespace to ensure the user feels a sense of calm and focus, free from the clutter of typical utility apps. The emotional response is one of "Digital Zen"—an intentional space for reflection and religious practice.

## Colors

The palette is rooted in a "Deep Emerald" primary tone, symbolizing life and paradise, contrasted against a "Subtle Gold" for accents of worth and enlightenment. The background is a warm, "Creamy Beige" which reduces eye strain compared to pure white and provides a parchment-like quality to the interface.

**Surface Strategy:**
- **Primary:** Use for high-priority actions and brand identity elements.
- **Secondary:** Use for progress indicators, rewards, and highlighting sacred text or milestones.
- **Tertiary:** Used for deep contrast or subtle background layering behind glass elements.
- **Background:** The canvas for all content, providing a soft, non-clinical foundation.
- **Glass Surfaces:** Pure white at 80% opacity, acting as the container for nearly all functional UI components.

## Typography

Typography in this design system is treated with editorial care. **Noto Serif** provides a timeless, scholarly feel for headings, perfectly accommodating the rhythmic beauty of both Latin and Arabic scripts. **IBM Plex Sans** is utilized for body text and labels, offering a structured, professional contrast that ensures high legibility for long-form reading and functional data.

**RTL Optimization:**
The system is natively designed for Arabic-first or bilingual contexts. Line heights for Noto Serif Arabic are increased by 20% relative to Latin counterparts to accommodate the verticality of Arabic glyphs without crowding.

## Layout & Spacing

The design system employs a **4-column fluid grid** for mobile devices, maximizing the limited horizontal space while maintaining elegant margins.

- **Horizontal Rhythm:** 24px side margins provide a "safe zone" that enhances the premium, spacious feel.
- **Vertical Rhythm:** An 8px baseline grid governs all spacing. Components and text blocks should be separated by multiples of 8px (16, 24, 32, etc.).
- **RTL Behavior:** The grid and all layout-dependent components (like carousels or icon-text pairs) must mirror horizontally when the language is set to Arabic.

## Elevation & Depth

Depth is achieved through layering and transparency rather than heavy shadows.

- **Frosted Glass:** All primary containers use a 20px Backdrop Blur with an 80% white opacity fill. 
- **Inner Stroke:** Every glass card must feature a 1px solid white inner border (stroke) at 40% opacity to simulate the edge of a physical glass pane catching light.
- **Soft Shadows:** If elevation is required to separate a card from a similar surface, use a very large, diffused shadow: `box-shadow: 0 20px 40px rgba(0, 53, 39, 0.05)`. The shadow color is a tinted version of the Primary Emerald to maintain a natural appearance.

## Shapes

The shape language is extremely soft and approachable. 

- **Containers:** Large glass cards use a corner radius between 24px and 32px to create a friendly, modern silhouette.
- **Interactive Elements:** Buttons and toggles are pill-shaped (fully rounded) to contrast against the more structured card shapes.
- **Iconography:** Use an 8-pointed Islamic star (Khatim) for specialized icons or progress milestones. These should maintain the same soft-corner treatment as the UI containers.

## Components

**Glassmorphic Cards**
The foundational container. Must include the 20px blur and the 1px white inner stroke. Use these for prayer times, daily verses, and community updates.

**Circular Progress Indicators**
Used for tracking goals (e.g., Quran reading progress). The track is a low-opacity Deep Emerald (#003527 at 10%), while the active fill is the Subtle Gold (#735c00). The stroke should be rounded.

**Floating Bottom Navigation**
A glassmorphic bar that sits 16px above the bottom edge of the screen. It should have a high backdrop-blur (30px) to ensure icons remain legible over any scrolling content.

**Pill-Shaped Toggles**
Active states use the Primary Emerald. The handle should always be white, appearing to "float" within the track.

**Input Fields**
Minimalist fields with no background fill; only a bottom border (1px) in a lightened Primary Emerald. Upon focus, the border transitions to Gold.

**Khatim Icons**
Custom 8-pointed star frames for avatars or badges. These serve as the primary gamification element, glowing with a soft gold outer blur when an achievement is unlocked.