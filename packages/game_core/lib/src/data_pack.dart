import 'dart:convert';
import 'domain.dart';

class DataPack {
  static const files = [
    'countries',
    'competitions',
    'clubs',
    'name_pools',
    'overrides/names',
  ];
  DataPack._(
    this.clubs,
    this.competitions,
    this.names,
    this.clubNames,
    this.playerNames,
  );
  final List<Json> clubs, competitions;
  final Map<String, List<String>> names;
  final Json clubNames, playerNames;

  static ({DataPack? pack, List<String> errors}) load(
    Map<String, String> filesByName,
  ) {
    final errors = <String>[];
    final data = <String, Object?>{};
    for (final key in files) {
      try {
        data[key] = jsonDecode(filesByName[key] ?? '');
      } on FormatException {
        errors.add('$key: invalid or missing JSON');
      }
    }
    List<Json> rows(String key) {
      final value = data[key];
      if (value is! List<Object?> ||
          value.isEmpty ||
          value.any((e) => e is! Json)) {
        errors.add('$key: expected records');
        return [];
      }
      return value.cast<Json>();
    }

    bool text(Object? v) => v is String && v.trim().isNotEmpty;
    final countries = rows('countries'),
        leagues = rows('competitions'),
        clubs = rows('clubs');
    for (final list in [countries, leagues, clubs]) {
      for (final key in ['id', 'name']) {
        final seen = <Object?>{};
        for (final row in list) {
          if (!text(row[key]) || !seen.add(row[key])) {
            errors.add('$key: missing or duplicate ${row[key]}');
          }
        }
      }
    }
    final names = <String, List<String>>{};
    final pools = data['name_pools'];
    for (final c in countries) {
      final id = c['id'];
      final pool = pools is Json ? pools[id] : null;
      if (id is! String) continue;
      final parts = <List<String>>[];
      for (final key in ['first', 'last']) {
        final v = pool is Json ? pool[key] : null;
        if (v is! List<Object?> || v.any((e) => !text(e))) {
          errors.add('$id: invalid $key pool');
          continue;
        }
        parts.add(v.cast<String>());
      }
      if (parts.length == 2) {
        names[id] = {
          for (final f in parts.first)
            for (final l in parts.last) '$f $l',
        }.toList();
        if (names[id]!.length < 25) {
          errors.add('$id: insufficient unique names');
        }
      }
    }
    final leagueIds = <Object?>{};
    for (final row in leagues) {
      final id = row['id'],
          kind = row['kind'],
          tier = row['tier'],
          up = row['promote'],
          down = row['relegate'];
      if (!names.containsKey(row['country']) ||
          !['league', 'cup'].contains(kind) ||
          tier is! int ||
          up is! int ||
          down is! int ||
          up < 0 ||
          down < 0) {
        errors.add('$id: invalid competition rules');
        continue;
      }
      if (kind == 'league') {
        leagueIds.add(id);
        final size = clubs.where((c) => c['league'] == id).length;
        if (tier < 1 || size < 2 || up + down > size) {
          errors.add('$id: invalid tier or league size');
        }
        for (final adjacent in [
          (tier - 1, up, 'relegate'),
          (tier + 1, down, 'promote'),
        ]) {
          if (adjacent.$2 > 0 &&
              !leagues.any(
                (l) =>
                    l['kind'] == 'league' &&
                    l['country'] == row['country'] &&
                    l['tier'] == adjacent.$1 &&
                    l[adjacent.$3] == adjacent.$2,
              )) {
            errors.add('$id: inconsistent promotion/relegation');
          }
        }
      } else if (tier != 0 || up + down != 0) {
        errors.add('$id: invalid cup rules');
      }
    }
    if (leagueIds.isEmpty) errors.add('missing league');
    for (final c in clubs) {
      final rep = c['reputation'], budget = c['budget'], cap = c['capacity'];
      if (!leagueIds.contains(c['league']) ||
          !text(c['shortName']) ||
          rep is! int ||
          rep < 1 ||
          rep > 100 ||
          budget is! int ||
          budget < 0 ||
          cap is! int ||
          cap < 1) {
        errors.add('${c["id"]}: invalid club');
      }
      for (final key in ['primary', 'secondary']) {
        if (!RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch('${c[key]}')) {
          errors.add('${c["id"]}: invalid $key color');
        }
      }
    }
    final overrides = data['overrides/names'];
    final cn = overrides is Json ? overrides['clubs'] : null,
        pn = overrides is Json ? overrides['players'] : null;
    if (cn is! Json || pn is! Json) {
      errors.add('invalid overrides');
      return (pack: null, errors: errors);
    }
    final ids = clubs.map((c) => c['id']).toSet();
    for (final e in cn.entries) {
      final v = e.value;
      if (!ids.contains(e.key) ||
          v is! Json ||
          !text(v['name']) ||
          !text(v['shortName'])) {
        errors.add('invalid club override ${e.key}');
      }
    }
    final slots = <String>{};
    final finalNames = <String>{};
    for (final club in clubs) {
      final override = cn[club['id']];
      final name = override is Json ? override['name'] : club['name'];
      if (name is String && !finalNames.add(name.trim().toLowerCase())) {
        errors.add('duplicate club name after overrides: $name');
      }
      final reputation = club['reputation'];
      if (reputation is! int) continue;
      final renamed = <String>{};
      for (var i = 1; i <= BalanceConfig.generatedSquadSize(reputation); i++) {
        final slot = '${club["id"]}-$i';
        slots.add(slot);
        final overrideName = pn[slot];
        if (overrideName is String &&
            !renamed.add(overrideName.trim().toLowerCase())) {
          errors.add('duplicate player override in ${club["id"]}');
        }
      }
    }
    for (final e in pn.entries) {
      if (!text(e.value) || !slots.contains(e.key)) {
        errors.add('invalid player override ${e.key}');
      }
    }
    return (
      pack: errors.isEmpty ? DataPack._(clubs, leagues, names, cn, pn) : null,
      errors: errors,
    );
  }
}
