import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/style.dart';
import 'choice_menu.dart';

/// A line of the settings with its choice: the name, and the field that
/// opens the menu (Low End's settings). With large text the field goes under
/// the name, as wide as the page. Every text is written in capitals; a
/// screen reader hears it as it is.
class MenuTile<T> extends StatelessWidget {
  const MenuTile({
    super.key,
    required this.title,
    this.hint,
    required this.selected,
    required this.choices,
    required this.onSelected,
  });

  final String title;

  /// A line under the name and the field.
  final String? hint;
  final T selected;
  final Map<T, String> choices;
  final ValueChanged<T> onSelected;

  /// One width for every field, so that their edges line up.
  static const fieldWidth = 184.0;

  /// From this text scale on, the field goes under the name.
  static const stackedFrom = 1.15;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final stacked = scale >= stackedFrom;
    final name = Text(title.toUpperCase(), semanticsLabel: title);
    final field = Builder(
      builder: (context) => _Field(
        label: title,
        value: choices[selected]!,
        onTap: () async {
          final picked = await showChoiceMenu<T>(
            anchor: context,
            selected: selected,
            choices: [
              for (final e in choices.entries)
                Choice(value: e.key, title: e.value.toUpperCase()),
            ],
          );
          if (picked != null) onSelected(picked);
        },
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          contentPadding: const EdgeInsetsDirectional.fromSTEB(12, 4, 12, 4),
          title: name,
          trailing: stacked
              ? null
              : SizedBox(
                  width: math.min(
                    fieldWidth * math.max(1, scale),
                    MediaQuery.sizeOf(context).width * 0.5,
                  ),
                  child: field,
                ),
        ),
        if (stacked)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: field,
          ),
        if (hint case final hint?)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Text(
              hint.toUpperCase(),
              semanticsLabel: hint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

/// The field of a [MenuTile] (Low End's `LabeledField`): the value in an
/// outline, with the caret of a menu. A long value shrinks a little, it is
/// never cut.
class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value, required this.onTap});

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge;
    const radius = BorderRadius.all(Radius.circular(RoundShape.fieldRadius));
    return Semantics(
      button: true,
      label: label,
      value: value,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: InputDecorator(
          decoration: const InputDecoration(
            border: OutlineInputBorder(borderRadius: radius),
            contentPadding: EdgeInsets.fromLTRB(12, 14, 4, 14),
            suffixIcon: Icon(Icons.arrow_drop_down),
            suffixIconConstraints: BoxConstraints(minWidth: 28, minHeight: 24),
          ),
          child: Stack(
            children: [
              // Keeps the height of a whole line when the words shrink.
              SizedBox(
                width: double.infinity,
                child: Text('', style: style),
              ),
              Positioned.fill(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(value.toUpperCase(), style: style),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
