import 'dart:async';

import 'package:flutter/material.dart';
import 'package:foodfinder/src/config/utils/styles/app_colors.dart';

import '../../../config/utils/managers/app_assets.dart';
import 'package:foodfinder/src/presentation/Modules/Favourite/FavouritesPage.dart';

import '../../../data/Remote/RemoteHttpRequest.dart';
import '../../../domain/models/FoodModel.dart';
import '../Theme/ThemeButton.dart';
import 'Builders/FoodICard.dart';

class HomePage extends StatefulWidget {
  final bool isWeb;

  /// Optional API for tests; defaults to the real meal API.
  final HttpRequestPage? api;

  const HomePage({super.key, required this.isWeb, this.api});

  @override
  State<HomePage> createState() => _HomeState();
}

enum _Status { loading, ready, error }

class _HomeState extends State<HomePage> {
  static const _debounce = Duration(milliseconds: 400);
  static const _feedSize = 10;

  late final HttpRequestPage _api = widget.api ?? HttpRequestPage();
  final TextEditingController _controller = TextEditingController();

  List<Meal> _feed = [];
  List<Meal> _results = [];
  String _query = '';
  _Status _status = _Status.loading;
  String _error = '';
  Timer? _timer;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // Pork dishes are hidden, as before.
  List<Meal> _visible(List<Meal> meals) =>
      meals.where((m) => m.strCategory != 'Pork').toList();

  /// Loads either the search results for the current query, or a fresh feed
  /// of ten dishes. Runs once per call, never from build().
  Future<void> _load() async {
    final id = ++_requestId;
    final query = _query;
    setState(() => _status = _Status.loading);
    try {
      final meals = query.isEmpty
          ? await _api.fetchRandomMeals(count: _feedSize)
          : await _api.searchMeals(query);
      if (!mounted || id != _requestId) return;
      setState(() {
        if (query.isEmpty) {
          _feed = _visible(meals);
        } else {
          _results = _visible(meals);
        }
        _status = _Status.ready;
      });
    } catch (e) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _error = e.toString();
        _status = _Status.error;
      });
    }
  }

  void _onChanged(String value) {
    _timer?.cancel();
    setState(() {}); // refresh the clear button
    _timer = Timer(_debounce, () => _applyQuery(value));
  }

  void _applyQuery(String value) {
    _timer?.cancel();
    final query = value.trim();
    if (query == _query) return;
    _query = query;
    if (query.isEmpty && _feed.isNotEmpty) {
      _requestId++;
      setState(() => _status = _Status.ready);
    } else {
      _load();
    }
  }

  void _clear() {
    _controller.clear();
    _applyQuery('');
    setState(() {});
  }

  List<Meal> get _shown => _query.isEmpty ? _feed : _results;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(context),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: TextField(
              controller: _controller,
              onChanged: _onChanged,
              onSubmitted: _applyQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: _clear,
                      ),
                hintText: 'Search dishes',
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stripHeight = MediaQuery.of(context).size.height * 0.05;
                return SizedBox(
                  height: stripHeight,
                  width: double.infinity,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) => Image.asset(
                      AppAssets.assetsHomeAnimation,
                      width: constraints.maxWidth,
                      height: stripHeight,
                      fit: BoxFit.fill,
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(child: _body(scheme)),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 8, 0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  const TextSpan(children: [
                    TextSpan(text: 'Hey '),
                    TextSpan(
                        text: 'Foodie!',
                        style: TextStyle(color: AppColors.brand)),
                  ]),
                  style: text.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  'What are we cooking today?',
                  style:
                      text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (widget.isWeb) getFavPage(),
          const ThemeHeader(),
        ],
      ),
    );
  }

  Widget _body(ColorScheme scheme) {
    switch (_status) {
      case _Status.loading:
        return const Center(child: CircularProgressIndicator());
      case _Status.error:
        return _message(
          icon: Icons.wifi_off_rounded,
          title: 'Something went wrong',
          detail: _error,
          action: FilledButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        );
      case _Status.ready:
        final meals = _shown;
        if (meals.isEmpty) {
          return _message(
            icon: Icons.search_off_rounded,
            title: 'No dishes found',
            detail: _query.isEmpty
                ? 'Pull down to try again.'
                : 'Nothing matches "$_query".',
            action: _query.isEmpty
                ? null
                : TextButton(
                    onPressed: _clear, child: const Text('Clear search')),
          );
        }
        return RefreshIndicator(
          color: scheme.primary,
          onRefresh: _load,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            itemCount: meals.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) => FoodItemBuilder(
              foodModel: meals[index],
              index: index,
            ),
          ),
        );
    }
  }

  Widget _message({
    required IconData icon,
    required String title,
    required String detail,
    Widget? action,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // Scrollable so pull to refresh still works on the empty state.
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
        children: [
          Icon(icon, size: 56, color: scheme.onSurfaceVariant),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(detail,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          if (action != null) ...[
            const SizedBox(height: 20),
            Center(child: action),
          ],
        ],
      ),
    );
  }

  Widget getFavPage() {
    return IconButton(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => Scaffold(
                  appBar: AppBar(
                    leading: IconButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.arrow_back_ios_outlined),
                    ),
                  ),
                  body: FavouritesPage())));
        },
        icon: const Icon(
          Icons.favorite_border_rounded,
          color: AppColors.brand,
        ));
  }
}
