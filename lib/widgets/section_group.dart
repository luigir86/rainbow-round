import 'package:material_ui/material_ui.dart';

import '../app/style.dart';
import '../app/theme.dart';

/// A titled group of settings, as Android's own settings and Low End draw
/// it: the title in the accent, announced as a heading, and each line on its
/// own block of a raised surface, the blocks a hair apart and rounded at the
/// two ends of the group.
class SectionGroup extends StatelessWidget {
  const SectionGroup({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  /// How far the blocks stand in from the screen's edges.
  static const margin = 12.0;

  /// The gap between two blocks.
  static const gap = 2.0;

  /// The corners inside a group, between two of its blocks.
  static const innerRadius = 4.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = RoundColors.of(context).pressFill;
    final last = children.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title case final title?)
          Semantics(
            header: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Text(
                title.toUpperCase(),
                semanticsLabel: title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        for (final (i, child) in children.indexed)
          _Block(first: i == 0, last: i == last, child: child),
      ],
    );
  }
}

/// One line of a [SectionGroup] on its block.
class _Block extends StatelessWidget {
  const _Block({required this.first, required this.last, required this.child});

  final bool first;
  final bool last;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const outer = Radius.circular(RoundShape.radius);
    const inner = Radius.circular(SectionGroup.innerRadius);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        SectionGroup.margin,
        0,
        SectionGroup.margin,
        last ? 0 : SectionGroup.gap,
      ),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: first ? outer : inner,
            bottom: last ? outer : inner,
          ),
        ),
        // The lines keep their words clear of the rounded edge, but closer
        // than on the bare ground: the block is already inset.
        child: ListTileTheme.merge(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          child: child,
        ),
      ),
    );
  }
}
