import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:ui/theme/theme_context.dart';
import 'package:ui/widgets/flclash/liquid_glass.dart';
import 'package:ui/widgets/omni_glass.dart';

/// Shared Kinetix accents; semantic state colors must not imply engine activity.
abstract final class KinetixColors {
  static const canvas = Color(0xFF05060A);
  static const cyan = Color(0xFF38BDF8);
  static const violet = Color(0xFF818CF8);
  static const local = Color(0xFF10B981);
  static const cloud = Color(0xFF60A5FA);
  static const warning = Color(0xFFF59E0B);
  static const accent = LinearGradient(colors: [cyan, violet]);
}

/// Bounded frost for non-shader surfaces. A parent pane owns nested glass;
/// accessibility settings can disable blur without losing the surface contrast.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkTheme;
    final nested = LiquidGlassSurfaceScope.of(context);
    final blur =
        LiquidGlassScope.of(context) &&
        !MediaQuery.disableAnimationsOf(context) &&
        !nested;
    final content = DecoratedBox(
      decoration: BoxDecoration(
        color: nested
            ? Colors.transparent
            : !blur
            ? context.omniPalette.surfacePrimary
            : dark
            ? const Color(0x94121622)
            : context.omniPalette.surfacePrimary.withValues(alpha: 0.92),
        borderRadius: borderRadius,
        border: Border.all(
          width: 1,
          color: dark
              ? const Color(0x24FFFFFF)
              : context.omniPalette.borderSubtle,
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
    return ClipRRect(
      borderRadius: borderRadius,
      child: blur
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: content,
            )
          : content,
    );
  }
}

/// Uses the existing shader/capture owner instead of stacking blur passes.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) =>
      OmniGlassCard(padding: padding, child: child);
}

class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassAppBar({super.key, required this.title, this.actions});
  final String title;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    title: Text(title),
    actions: actions,
    flexibleSpace: const GlassContainer(
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.zero,
      child: SizedBox.expand(),
    ),
    backgroundColor: Colors.transparent,
  );
}

/// Layout-only composer surface. The existing chat controller owns submission,
/// focus, attachments, cancellation, and the active ACP turn.
class GlassComposer extends StatelessWidget {
  const GlassComposer({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: GlassContainer(padding: const EdgeInsets.all(12), child: child),
    ),
  );
}
