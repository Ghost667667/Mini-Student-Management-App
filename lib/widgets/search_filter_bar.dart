import 'package:flutter/material.dart';

import '../state/student_store.dart';

/// Name search box and course filter dropdown.
///
/// Side by side when there is room, stacked on narrow screens.
class SearchFilterBar extends StatefulWidget {
  const SearchFilterBar({super.key, required this.store});

  final StudentStore store;

  @override
  State<SearchFilterBar> createState() => _SearchFilterBarState();
}

class _SearchFilterBarState extends State<SearchFilterBar> {
  late final TextEditingController _searchController =
      TextEditingController(text: widget.store.searchQuery);

  @override
  void initState() {
    super.initState();
    widget.store.addListener(_syncSearchText);
  }

  @override
  void dispose() {
    widget.store.removeListener(_syncSearchText);
    _searchController.dispose();
    super.dispose();
  }

  /// Empties the text box when filters are cleared from elsewhere
  /// (the "Clear search and filter" button).
  void _syncSearchText() {
    if (widget.store.searchQuery.isEmpty &&
        _searchController.text.trim().isNotEmpty) {
      _searchController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;

    final searchField = TextField(
      controller: _searchController,
      onChanged: store.setSearchQuery,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        labelText: 'Search by name',
        prefixIcon: const Icon(Icons.search),
        isDense: true,
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _searchController,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    store.setSearchQuery('');
                  },
                ),
        ),
      ),
    );

    final courseFilter = ListenableBuilder(
      listenable: store,
      builder: (context, _) => InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Filter by course',
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String?>(
            value: store.courseFilter,
            isExpanded: true,
            onChanged: store.setCourseFilter,
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('All courses'),
              ),
              for (final course in store.courses)
                DropdownMenuItem<String?>(
                  value: course,
                  child: Text(course, overflow: TextOverflow.ellipsis),
                ),
            ],
          ),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 520) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              searchField,
              const SizedBox(height: 12),
              courseFilter,
            ],
          );
        }
        return Row(
          children: [
            Expanded(flex: 3, child: searchField),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: courseFilter),
          ],
        );
      },
    );
  }
}
