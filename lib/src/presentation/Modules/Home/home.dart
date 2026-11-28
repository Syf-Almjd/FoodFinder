import 'dart:async';

import 'package:flutter/material.dart';

import '../../../config/themes/pal.dart';
import '../../../data/Remote/RemoteHttpRequest.dart';
import '../../../domain/models/FoodModel.dart';
import '../../Shared/ui.dart';
import '../Theme/theme_reveal.dart';
import 'detailsPage.dart';

class HomePage extends StatefulWidget {
  final bool isWeb;

  const HomePage({super.key, required this.isWeb});

  @override
  State<HomePage> createState() => _HomeState();
}

class _HomeState extends State<HomePage> {
  List<Meal> meals = [];
  bool loading = true;
  bool searching = false;
  bool failed = false; // the meal service did not answer
  int _searchId = 0;
  Timer? _debounce;
  String category = 'All';
  final TextEditingController _ctl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadRandom();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctl.dispose();
    super.dispose();
  }

  /// No Pork (kept on purpose). The old 15-letter name limit is gone: it had no recorded reason and
  /// it hid valid meals. The tiles now wrap long names to two lines.
  bool _ok(Meal m) => m.strCategory != 'Pork' && (m.strMeal ?? '').isNotEmpty;

  Future<void> _loadRandom() async {
    final id = ++_searchId;
    setState(() {
      loading = true;
      searching = false;
      failed = false;
      meals = [];
      category = 'All';
    });
    var tries = 0;
    var answered = false;
    while (mounted && id == _searchId && meals.length < 10 && tries < 30) {
      tries++;
      final v = await HttpRequestPage().getFoodData();
      if (!mounted || id != _searchId) return;
      if (v != null) answered = true;
      final list = v?.meals;
      if (list != null &&
          list.isNotEmpty &&
          _ok(list[0]) &&
          !meals.any((e) => e.idMeal == list[0].idMeal)) {
        setState(() {
          meals = [...meals, list[0]];
          loading = false;
        });
      }
    }
    if (mounted && id == _searchId) {
      setState(() {
        loading = false;
        failed = !answered;
      });
    }
  }

  Future<void> _search(String q) async {
    final term = q.trim();
    if (term.isEmpty) return _loadRandom();
    final id = ++_searchId;
    setState(() {
      loading = true;
      searching = true;
      failed = false;
      meals = [];
      category = 'All';
    });
    final v = await HttpRequestPage().searchFoodData(term);
    if (!mounted || id != _searchId) return;
    setState(() {
      meals = (v?.meals ?? <Meal>[]).where(_ok).toList();
      failed = v == null;
      loading = false;
    });
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () => _search(value));
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final cats = <String>{
      for (final m in meals)
        if ((m.strCategory ?? '').isNotEmpty) m.strCategory!
    }.toList()
      ..sort();
    final shown = category == 'All'
        ? meals
        : meals.where((m) => m.strCategory == category).toList();
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    child: ScreenTitle(
                        kicker: _greeting(),
                        first: 'What are we',
                        second: 'cooking?')),
                const ThemeToggle(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _ctl,
              onChanged: _onChanged,
              onSubmitted: (v) {
                _debounce?.cancel();
                _search(v);
              },
              textInputAction: TextInputAction.search,
              style: TextStyle(fontSize: 16, color: p.text),
              decoration: InputDecoration(
                hintText: 'Search meals',
                prefixIcon: Icon(Icons.search_rounded, color: p.muted),
              ),
            ),
          ),
          if (cats.length > 1)
            SizedBox(
              height: 64,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                children: [
                  for (final c in ['All', ...cats])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _Chip(
                          label: c,
                          selected: c == category,
                          onTap: () => setState(() => category = c)),
                    ),
                ],
              ),
            )
          else
            const SizedBox(height: 12),
          Expanded(child: _body(shown)),
        ],
      ),
    );
  }

  Widget _body(List<Meal> shown) {
    if (loading && meals.isEmpty) return const SkeletonList();
    return RefreshIndicator(
      onRefresh: () => searching ? _search(_ctl.text) : _loadRandom(),
      child: shown.isEmpty
          ? ListView(children: [
              SizedBox(
                  height: 320,
                  child: failed
                      ? const EmptyState(
                          icon: Icons.cloud_off_rounded,
                          title: "Can't reach the meal service",
                          hint:
                              'Check your connection, then pull down to try again. Saved meals still work offline.')
                      : const EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No meals found',
                          hint: 'Try another word or a shorter one.'))
            ])
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
              itemCount: shown.length,
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MealTile(
                  meal: shown[i],
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => DetailsPage(shown[i]))),
                ),
              ),
            ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Chip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Material(
      color: selected ? p.accent : p.card,
      shape: StadiumBorder(
          side: BorderSide(color: selected ? p.accent : p.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          child: Text(label,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: selected ? p.onAccent : p.text)),
        ),
      ),
    );
  }
}
