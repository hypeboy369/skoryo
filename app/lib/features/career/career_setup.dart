import 'package:flutter/material.dart';
import 'package:game_core/game_core.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

class ManagerPortrait extends StatelessWidget {
  const ManagerPortrait({super.key, required this.index, this.size = 48});
  final int index;
  final double size;
  static const count = 3;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Image.asset(
      'assets/managers/manager_${index >= 0 && index < count ? index : 0}.png',
      width: size,
      height: size,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    ),
  );
}

class CareerSetup extends StatefulWidget {
  const CareerSetup({
    super.key,
    required this.initial,
    required this.data,
    required this.busy,
    required this.onStart,
  });
  final World initial;
  final DataPack data;
  final bool busy;
  final Future<void> Function(World world) onStart;

  @override
  State<CareerSetup> createState() => _CareerSetupState();
}

class _CareerSetupState extends State<CareerSetup> {
  final name = TextEditingController();
  final seed = TextEditingController(text: '1');
  final form = GlobalKey<FormState>();
  late World preview = widget.initial;
  late CompetitionId leagueId = preview.leagues.first.id;
  late ClubId selected = preview.leagues.first.members.first;
  int avatar = 0;
  bool choosingClub = false;

  @override
  void dispose() {
    name.dispose();
    seed.dispose();
    super.dispose();
  }

  void viewClubs() {
    if (!form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final value = int.parse(seed.text.trim());
    setState(() {
      if (value != preview.seed) {
        preview = WorldGenerator(value, widget.data).generate();
      }
      choosingClub = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final palette = ColorScheme.fromSeed(
      seedColor: const Color(0xff365677),
      brightness: Theme.of(context).brightness,
    );
    return Theme(
      data: Theme.of(context).copyWith(colorScheme: palette),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Card(
            color: palette.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: palette.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: choosingClub ? clubs(s, palette) : profile(s, palette),
            ),
          ),
        ),
      ),
    );
  }

  Widget profile(AppLocalizations s, ColorScheme palette) => Form(
    key: form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.managerProfile,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: s.managerName,
            border: const OutlineInputBorder(),
          ),
          validator: (text) =>
              (text ?? '').trim().isEmpty ? s.invalidInput : null,
        ),
        const SizedBox(height: 16),
        Text(s.choosePortrait),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < ManagerPortrait.count; i++)
              Semantics(
                selected: avatar == i,
                button: true,
                label: s.portraitNumber(i + 1),
                child: InkWell(
                  onTap: () => setState(() => avatar = i),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      border: Border.all(
                        width: 3,
                        color: avatar == i
                            ? palette.primary
                            : palette.outlineVariant,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ManagerPortrait(index: i, size: 64),
                  ),
                ),
              ),
          ],
        ),
        ExpansionTile(
          maintainState: true,
          tilePadding: EdgeInsets.zero,
          title: Text(s.worldSettings),
          children: [
            TextFormField(
              controller: seed,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              decoration: InputDecoration(labelText: s.worldSeed),
              validator: (text) => int.tryParse((text ?? '').trim()) == null
                  ? s.invalidInput
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: viewClubs, child: Text(s.viewClubs)),
      ],
    ),
  );

  Widget clubs(AppLocalizations s, ColorScheme palette) {
    final league = preview.leagues.firstWhere((l) => l.id == leagueId);
    final money = NumberFormat.compactCurrency(
      locale: s.localeName,
      symbol: '€',
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: ManagerPortrait(index: avatar),
          title: Text(name.text.trim()),
          trailing: TextButton(
            onPressed: widget.busy
                ? null
                : () => setState(() => choosingClub = false),
            child: Text(s.back),
          ),
        ),
        Text(s.chooseClub, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        DropdownButtonFormField<CompetitionId>(
          initialValue: leagueId,
          decoration: InputDecoration(
            labelText: s.chooseLeague,
            border: const OutlineInputBorder(),
          ),
          isExpanded: true,
          items: [
            for (final l in preview.leagues)
              DropdownMenuItem(value: l.id, child: Text(l.name)),
          ],
          onChanged: widget.busy
              ? null
              : (value) {
                  if (value == null) return;
                  setState(() {
                    leagueId = value;
                    selected = preview.leagues
                        .firstWhere((l) => l.id == value)
                        .members
                        .first;
                  });
                },
        ),
        const SizedBox(height: 8),
        for (final c in preview.clubs.where(
          (c) => league.members.contains(c.id),
        ))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ListTile(
              selected: c.id == selected,
              selectedTileColor: palette.primaryContainer,
              selectedColor: palette.onPrimaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: palette.outlineVariant),
              ),
              title: Text(c.name),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${s.startingStrength}  ${QuickSimulator.strength(c).round()}/100\n${s.budget}  ${money.format(c.budget.amount)}   ·   ${s.boardGoal}  ${s.topRank(preview.targetRankFor(c, league))}',
                  ),
                  if (c.id == selected)
                    FilledButton(
                      onPressed: widget.busy
                          ? null
                          : () => widget.onStart(
                              startCareer(
                                preview,
                                name.text,
                                selected,
                                avatar: avatar,
                              ),
                            ),
                      child: Text(s.startCareer),
                    ),
                ],
              ),
              trailing: Icon(
                c.id == selected ? Icons.check_circle : Icons.circle_outlined,
              ),
              onTap: widget.busy ? null : () => setState(() => selected = c.id),
            ),
          ),
      ],
    );
  }
}
