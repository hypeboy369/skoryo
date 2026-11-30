import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/components.dart';
import '../../../shared/design.dart';
import '../../career/career_screen.dart';

class ClubShell extends StatelessWidget {
  const ClubShell({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onLanguage,
    required this.onTheme,
    required this.onGallery,
  });
  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onLanguage, onTheme, onGallery;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final labels = [s.home, s.squad, s.tactic, s.transfer, s.club];
    const icons = [
      Icons.home_outlined,
      Icons.groups_outlined,
      Icons.dashboard_outlined,
      Icons.swap_horiz,
      Icons.shield_outlined,
    ];
    final messages = [
      s.emptyHome,
      s.emptySquad,
      s.emptyTactic,
      s.emptyTransfer,
      s.emptyClub,
    ];
    return LayoutBuilder(
      builder: (context, limits) {
        final rail = limits.maxWidth >= Design.tablet;
        final wide = limits.maxWidth >= Design.desktop;
        final overview = SectionCard(
          s.clubName,
          StatTile(s.budget, s.sampleBudget),
        );
        final section = SectionCard(labels[index], EmptyState(messages[index]));
        return Scaffold(
          appBar: AppBar(
            leading: Center(child: ClubBadge(s.initials, Design.club)),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.gameDate, style: Theme.of(context).textTheme.titleSmall),
                Text(
                  s.sampleBudget,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            actions: [TextButton(onPressed: null, child: Text(s.advance))],
          ),
          bottomNavigationBar: rail
              ? null
              : NavigationBar(
                  selectedIndex: index,
                  onDestinationSelected: onSelect,
                  destinations: [
                    for (var i = 0; i < labels.length; i++)
                      NavigationDestination(
                        icon: Icon(icons[i]),
                        label: labels[i],
                      ),
                  ],
                ),
          body: SafeArea(
            child: Row(
              children: [
                if (rail)
                  NavigationRail(
                    selectedIndex: index,
                    onDestinationSelected: onSelect,
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (var i = 0; i < labels.length; i++)
                        NavigationRailDestination(
                          icon: Icon(icons[i]),
                          label: Text(labels[i]),
                        ),
                    ],
                  ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(Design.inset),
                    children: [
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: section),
                            Expanded(child: overview),
                          ],
                        )
                      else
                        section,
                      if (index == 0) ...[
                        Text(
                          s.appName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(s.versionLabel('1.0.0')),
                        Wrap(
                          spacing: Design.gap,
                          children: [
                            TextButton(
                              onPressed: onLanguage,
                              child: Text(s.switchLanguage),
                            ),
                            TextButton(
                              onPressed: onTheme,
                              child: Text(
                                Theme.of(context).brightness == Brightness.dark
                                    ? s.lightMode
                                    : s.darkMode,
                              ),
                            ),
                            if (kDebugMode)
                              TextButton(
                                onPressed: onGallery,
                                child: Text(s.gallery),
                              ),
                            FilledButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => const CareerScreen(),
                                ),
                              ),
                              child: Text(s.career),
                            ),
                            TextButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const CareerScreen(quick: true),
                                ),
                              ),
                              child: Text(s.quickMatch),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
