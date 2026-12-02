import 'package:flutter/material.dart';

/// Spacing scale. Every padding, gap and margin in the app comes from here.
abstract final class Insets {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Horizontal padding for screen content.
  static const EdgeInsets screen = EdgeInsets.symmetric(horizontal: xl);
}

/// Corner radii. Cards and sheets lean rounded to keep the look friendly.
abstract final class Radii {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;
  static const double pill = 999;

  static const BorderRadius xsAll = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Fixed component sizes.
abstract final class Sizes {
  /// Minimum touch target, per Material and WCAG guidance.
  static const double tapTarget = 48;
  static const double iconXs = 14;
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double iconXl = 32;
  static const double avatar = 48;
  static const double avatarLg = 88;
  static const double thumbnail = 104;
  static const double featuredCardHeight = 300;
  static const double heroHeight = 360;
  static const double marker = 48;
  static const double markerSelected = 60;
  static const double stepper = 56;
  static const double progressBar = 6;
  static const double indicatorDot = 8;
  static const double indicatorDotActive = 24;
  static const double emptyIllustration = 160;
  static const double successBadge = 112;
  static const double maxContentWidth = 640;
  static const double navigationBar = 72;
  static const double bottomCard = 132;
  static const double ticketStub = 72;
  static const double ticketThumbnail = 72;

  /// The phone width column the app sits in on wide browser windows.
  static const double phoneFrameWidth = 412;
  static const double phoneFrameMaxHeight = 900;

  /// Desktop windows at least this wide and this tall show the app in the
  /// phone column. Landscape phones are far shorter.
  static const double phoneFrameBreakpoint = 720;
  static const double phoneFrameMinWindowHeight = 560;

  /// Windows at least this wide also show the introduction beside it.
  static const double phoneFrameIntroBreakpoint = 1080;
  static const double phoneFrameIntroWidth = 360;
}

/// Animation timings and curves, kept in one place so motion feels consistent.
abstract final class Motion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
  static const Duration celebrate = Duration(milliseconds: 900);
  static const Duration shimmer = Duration(milliseconds: 1400);

  /// Delay between items in a staggered list entrance.
  static const Duration stagger = Duration(milliseconds: 45);

  /// Items beyond this index appear without waiting for the stagger.
  static const int maxStaggeredItems = 8;

  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasised = Curves.easeOutBack;
  static const Curve spring = Curves.elasticOut;
}

/// Opacity steps for overlays, scrims and decorative layers.
abstract final class Opacities {
  static const double faint = 0.06;
  static const double subtle = 0.12;
  static const double soft = 0.24;
  static const double medium = 0.5;
  static const double strong = 0.72;
  static const double high = 0.9;
}
