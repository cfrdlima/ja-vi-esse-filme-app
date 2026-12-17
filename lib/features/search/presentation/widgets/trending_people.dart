import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../people/presentation/state/trending_people_notifier.dart';
import 'people_strip.dart';

/// "Atores em alta", no inicial da Buscar. Só aparece quando chega (override
/// `buscar.md`).
class TrendingPeople extends StatefulWidget {
  const TrendingPeople({super.key});

  @override
  State<TrendingPeople> createState() => _TrendingPeopleState();
}

class _TrendingPeopleState extends State<TrendingPeople> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<TrendingPeopleNotifier>().loadIfNeeded());
  }

  @override
  Widget build(BuildContext context) {
    final people = context.watch<TrendingPeopleNotifier>().people;
    if (people.isEmpty) return const SizedBox.shrink();
    return PeopleStrip(
      title: AppLocalizations.of(context).trendingPeopleTitle,
      people: people,
      onTap: (person) =>
          context.go(AppRoutes.person(AppRoutes.search, person.id)),
    );
  }
}
