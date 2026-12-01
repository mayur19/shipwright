# Accessibility basics

Accessibility is good practice, widens the audience, and is a legal requirement
in some markets and sectors (check current laws for each market; WCAG is the
usual technical reference). Test the core loop screens with the screen reader
on (VoiceOver on iOS, TalkBack on Android) and the largest text size.

## Checklist

- [ ] Every button, icon and image that carries meaning has an accessible label;
      decorative images are hidden from the screen reader.
- [ ] Text scales with the system font size without being clipped or overlapping.
- [ ] Colour contrast meets WCAG AA for text and essential icons; information isn't
      conveyed by colour alone.
- [ ] Tap targets are at least the platform minimum (check Apple HIG and Material
      guidance for the current numbers).
- [ ] Focus/reading order follows the visual order; custom controls expose role and state.
- [ ] Reduce Motion is respected: animations are skipped, but the result is still shown.
- [ ] Captions or transcripts for essential audio/video.
- [ ] Errors are announced and explained in text, not only in colour or by shaking.
- [ ] Time limits can be extended or turned off where possible.

## Per stack

- `flutter`: `Semantics` widgets and `semanticsLabel`; test with
  `flutter test` and the accessibility guideline matchers (`meetsGuideline`);
  respect `MediaQuery` text scaling and `disableAnimations`.
- `expo`: `accessibilityLabel`, `accessibilityRole`, `accessible`; check
  `AccessibilityInfo` for reduce-motion and screen-reader state.
- `native`: SwiftUI `.accessibilityLabel`/`.accessibilityHint`, Dynamic Type;
  Compose `Modifier.semantics` / `contentDescription`; Xcode Accessibility
  Inspector and Android Accessibility Scanner.

File anything not fixed now as an issue with the `issue-workflow` labels.
