import 'package:flutter/material.dart';
import 'package:game_core/game_core.dart';

import '../../l10n/app_localizations.dart';

class StandingsScreen extends StatefulWidget {
  const StandingsScreen({super.key, required this.world});
  final World world;

  @override
  State<StandingsScreen> createState() => _StandingsState();
}

class _StandingsState extends State<StandingsScreen> {
  late Competition league = widget.world.division;

  @override
  Widget build(BuildContext context) {
    final world = widget.world;
    final s = AppLocalizations.of(context)!;
    final rows = world.table(league);
    final clubs = {for (final club in world.clubs) club.id: club};
    final colors = Theme.of(context).colorScheme;
    final highlight = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xff233e58)
        : const Color(0xffdeebf7);
    final numberStyle = Theme.of(context).textTheme.titleSmall;
    Widget cells(
      String rank,
      Widget club,
      String played,
      String difference,
      String points,
    ) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      child: Row(
        children: [
          SizedBox(width: 30, child: Text(rank)),
          Expanded(flex: 5, child: club),
          for (final value in [played, difference, points])
            Expanded(
              child: Text(value, textAlign: TextAlign.end, style: numberStyle),
            ),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(s.standings)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                DropdownButtonFormField<Competition>(
                  initialValue: league,
                  decoration: InputDecoration(labelText: s.chooseLeague),
                  isExpanded: true,
                  items: [
                    for (final l in world.leagues)
                      DropdownMenuItem(value: l, child: Text(l.name)),
                  ],
                  onChanged: (l) {
                    if (l != null) setState(() => league = l);
                  },
                ),
                const SizedBox(height: 12),
                cells(
                  '#',
                  Text(s.club),
                  s.playedShort,
                  s.goalDifferenceShort,
                  s.pointsShort,
                ),
                const Divider(height: 1),
                for (final (i, r) in rows.indexed) ...[
                  Material(
                    color: r.club == world.manager.club
                        ? highlight
                        : colors.surface,
                    child: InkWell(
                      onTap: () => showModalBottomSheet<void>(
                        context: context,
                        showDragHandle: true,
                        useSafeArea: true,
                        builder: (_) => Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                clubs[r.club]!.name,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              Text(s.tableRecord(r.wins, r.draws, r.losses)),
                              Text(s.tableGoals(r.goalsFor, r.goalsAgainst)),
                            ],
                          ),
                        ),
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: cells(
                          '${i + 1}',
                          Text(
                            clubs[r.club]!.name,
                            style: r.club == world.manager.club
                                ? const TextStyle(fontWeight: FontWeight.bold)
                                : null,
                          ),
                          '${r.played}',
                          '${r.goalsFor - r.goalsAgainst}',
                          '${r.points}',
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
