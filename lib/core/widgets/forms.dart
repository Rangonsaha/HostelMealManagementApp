import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/format.dart';
import 'package:hostel_meal/core/validators.dart';
import 'package:hostel_meal/core/l10n.dart';

/// Scrollable, keyboard-safe body for form screens, capped to a readable width.
class FormBody extends StatelessWidget {
  const FormBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(Space.page, Space.x2, Space.page, Space.x8),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ),
      ),
    );
  }
}

/// Vertical space between form fields.
class FieldGap extends StatelessWidget {
  const FieldGap({super.key, this.large = false});

  final bool large;

  @override
  Widget build(BuildContext context) => SizedBox(height: large ? Space.x6 : Space.x4);
}

/// A small label above a group of controls (not used for text fields, which float their own).
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.x2),
    child: Text(text, style: AppType.label.copyWith(color: context.palette.textSecondary)),
  );
}

/// A money input: large tabular figures after a fixed ৳ sign.
class AmountField extends StatelessWidget {
  const AmountField({super.key, required this.controller, this.label, this.autofocus = false});

  final TextEditingController controller;
  final String? label;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final big = AppType.title.tabular.copyWith(fontSize: 24, color: p.textPrimary);
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9০-৯.,]'))],
      textInputAction: TextInputAction.next,
      style: big,
      decoration: InputDecoration(
        labelText: label ?? context.l10n.amount,
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: Space.x4, right: Space.x2),
          child: Text(
            '৳',
            style: big.copyWith(color: p.textSecondary, fontWeight: FontWeight.w500),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
      validator: validateAmount,
    );
  }
}

/// A meal quantity input with − and + steppers around one text field.
class QuantityField extends StatelessWidget {
  const QuantityField({super.key, required this.controller, this.label, this.min = 1, this.max = 99, this.onChanged});

  final TextEditingController controller;
  final String? label;
  final double min;
  final double max;
  final VoidCallback? onChanged;

  void _step(double delta) {
    final current = parseDecimal(controller.text) ?? 0;
    var next = current + delta;
    if (next < min) next = current < min ? min : current;
    if (next > max) next = max;
    controller.text = formatQuantity(next);
    onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Widget stepper(IconData icon, String tip, double delta) => SizedBox(
      width: 52,
      height: 56,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(52, 56)),
        onPressed: () => _step(delta),
        child: Icon(icon, color: p.textPrimary, semanticLabel: tip),
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        stepper(Icons.remove_rounded, context.l10n.less, -1),
        const SizedBox(width: Space.x2),
        Expanded(
          child: TextFormField(
            controller: controller,
            textAlign: TextAlign.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9০-৯.]'))],
            style: AppType.heading.tabular.copyWith(fontSize: 18, color: p.textPrimary),
            decoration: InputDecoration(
              labelText: label ?? context.l10n.quantity,
              floatingLabelAlignment: FloatingLabelAlignment.center,
            ),
            validator: validateQuantity,
            onChanged: (_) => onChanged?.call(),
          ),
        ),
        const SizedBox(width: Space.x2),
        stepper(Icons.add_rounded, context.l10n.moreStep, 1),
      ],
    );
  }
}

/// One option of a [ChoiceField].
class Choice<T> {
  const Choice(this.value, this.label, {this.note});

  final T value;
  final String label;

  /// Optional second line, e.g. "inactive".
  final String? note;
}

/// Selectable tiles for a short list of options (meal type, category). Up to three
/// options share the row equally; more wrap. Takes part in form validation.
class ChoiceField<T> extends StatelessWidget {
  const ChoiceField({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
    this.validator,
  });

  final List<Choice<T>> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final String? label;
  final String? Function(T? value)? validator;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return FormField<T>(
      validator: (_) => validator?.call(value),
      builder: (state) {
        Widget tile(Choice<T> c) => _ChoiceTile(
          label: c.label,
          note: c.note,
          selected: c.value == value,
          error: state.hasError,
          onTap: () {
            onChanged(c.value);
            state.didChange(c.value);
          },
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (label != null) FieldLabel(label!),
            if (options.length <= 3)
              Row(
                children: [
                  for (var i = 0; i < options.length; i++) ...[
                    if (i > 0) const SizedBox(width: Space.x2),
                    Expanded(child: tile(options[i])),
                  ],
                ],
              )
            else
              Wrap(spacing: Space.x2, runSpacing: Space.x2, children: [for (final c in options) tile(c)]),
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(top: Space.x2, left: Space.x1),
                child: Text(state.errorText!, style: AppType.secondary.copyWith(color: p.error)),
              ),
          ],
        );
      },
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({required this.label, required this.selected, required this.onTap, this.note, this.error = false});

  final String label;
  final String? note;
  final bool selected;
  final bool error;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final border = selected ? p.primary : (error ? p.error : p.divider);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? p.primarySoft : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.sm),
          side: BorderSide(color: border, width: selected ? 1.5 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.sm),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kTouchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.x3, vertical: Space.x2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: AppType.body.copyWith(
                      color: selected ? p.primary : p.textPrimary,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  if (note != null)
                    Text(
                      note!,
                      style: AppType.caption.copyWith(color: p.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A value that can't be edited here, laid out like a field so forms keep their rhythm.
class ReadOnlyField extends StatelessWidget {
  const ReadOnlyField({super.key, required this.label, required this.value, this.helper});

  final String label;
  final String value;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        filled: true,
        fillColor: p.background,
        enabled: false,
      ),
      child: Text(value, style: AppType.body.copyWith(color: p.textPrimary)),
    );
  }
}

/// A switch row with a title and explanation, sized for touch.
class SwitchRow extends StatelessWidget {
  const SwitchRow({super.key, required this.title, this.subtitle, required this.value, required this.onChanged});

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.x3),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppType.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.w500),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: AppType.secondary.copyWith(color: p.textSecondary)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: Space.x3),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}
