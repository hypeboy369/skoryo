import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/components.dart';
import '../../../shared/design.dart';

class Gallery extends StatefulWidget {
  const Gallery({super.key});
  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  int selected = 1;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    void choose(String choice) async {
      final accepted = await showDialog<bool>(
        context: context,
        builder: (_) => ConfirmDialog(choice, s.cancel, s.confirm),
      );
      if (accepted == true && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(choice)));
      }
    }

    final options = [
      (label: s.calm, icon: Icons.spa),
      (label: s.motivate, icon: Icons.favorite),
      (label: s.demand, icon: Icons.bolt),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(s.gallery)),
      body: ListView(
        padding: const EdgeInsets.all(Design.inset),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: ClubBadge(s.initials, Design.club),
          ),
          SectionCard(
            s.squad,
            PlayerRow(
              position: s.position,
              name: s.sampleName,
              rating: StatTile(s.rating, '74'),
              condition: AttributeBar(s.condition, 90),
              morale: AttributeBar(s.morale, 75),
            ),
          ),
          SectionCard(
            s.press,
            SegmentedSetting(
              [
                (label: s.low, tradeoff: s.lowHint),
                (label: s.medium, tradeoff: s.mediumHint),
                (label: s.high, tradeoff: s.highHint),
              ],
              selected,
              (index) => setState(() => selected = index),
            ),
          ),
          DecisionCard(
            title: s.talk,
            body: s.talkBody,
            options: options,
            delegateLabel: s.delegateChoice,
            onChoice: (i) => choose(options[i].label),
            onDelegate: () => choose(s.delegateChoice),
          ),
          EmptyState(s.emptyTransfer),
        ],
      ),
    );
  }
}
