import 'package:flutter/material.dart';
import 'design.dart';

class ClubBadge extends StatelessWidget {
  const ClubBadge(this.initials, this.palette, {super.key});
  final String initials;
  final TeamPalette palette;
  @override
  Widget build(BuildContext context) => CircleAvatar(
    backgroundColor: palette.primary,
    foregroundColor: palette.secondary,
    child: Text(initials),
  );
}

class SectionCard extends StatelessWidget {
  const SectionCard(this.title, this.child, {super.key});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(Design.inset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: Design.gap),
          child,
        ],
      ),
    ),
  );
}

class StatTile extends StatelessWidget {
  const StatTile(this.label, this.value, {super.key});
  final String label, value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label),
      Text(value, style: Theme.of(context).textTheme.titleLarge),
    ],
  );
}

class AttributeBar extends StatelessWidget {
  const AttributeBar(this.label, this.value, {super.key});
  final String label;
  final int value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('$label · $value'),
      LinearProgressIndicator(value: value / 100, semanticsLabel: label),
    ],
  );
}

class PlayerRow extends StatelessWidget {
  const PlayerRow({
    super.key,
    required this.position,
    required this.name,
    required this.rating,
    required this.condition,
    required this.morale,
  });
  final String position, name;
  final StatTile rating;
  final AttributeBar condition, morale;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('$position · $name', style: Theme.of(context).textTheme.titleMedium),
      rating,
      condition,
      morale,
    ],
  );
}

class SegmentedSetting extends StatelessWidget {
  const SegmentedSetting(
    this.options,
    this.selected,
    this.onChanged, {
    super.key,
  });
  final List<({String label, String tradeoff})> options;
  final int selected;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: Design.gap,
        children: [
          for (var i = 0; i < options.length; i++)
            ChoiceChip(
              label: Text(options[i].label),
              selected: i == selected,
              onSelected: (_) => onChanged(i),
            ),
        ],
      ),
      Text(options[selected].tradeoff),
    ],
  );
}

class DecisionCard extends StatelessWidget {
  const DecisionCard({
    super.key,
    required this.title,
    required this.body,
    required this.options,
    required this.delegateLabel,
    required this.onChoice,
    required this.onDelegate,
  });
  final String title, body, delegateLabel;
  final List<({String label, IconData icon})> options;
  final ValueChanged<int> onChoice;
  final VoidCallback onDelegate;
  @override
  Widget build(BuildContext context) => SectionCard(
    title,
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(body),
        for (var i = 0; i < options.length; i++)
          TextButton.icon(
            onPressed: () => onChoice(i),
            icon: Icon(options[i].icon),
            label: Text(options[i].label),
          ),
        TextButton(onPressed: onDelegate, child: Text(delegateLabel)),
      ],
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) =>
      Text(text, style: Theme.of(context).textTheme.bodyLarge);
}

class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog(this.title, this.cancel, this.confirm, {super.key});
  final String title, cancel, confirm;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(title),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: Text(cancel),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, true),
        child: Text(confirm),
      ),
    ],
  );
}
