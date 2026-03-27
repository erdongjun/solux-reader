import 'package:flutter/material.dart';

class SearchBar extends StatefulWidget {
  final String content;
  final Function(int position) onResultSelected;
  final VoidCallback onClose;

  const SearchBar({
    super.key,
    required this.content,
    required this.onResultSelected,
    required this.onClose,
  });

  @override
  State<SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<SearchBar> {
  final TextEditingController _controller = TextEditingController();
  List<int> _results = [];
  int _currentIndex = -1;

  void _search(String query) {
    if (query.isEmpty) {
      setState(() {
        _results = [];
        _currentIndex = -1;
      });
      return;
    }

    final results = <int>[];
    final content = widget.content.toLowerCase();
    final searchQuery = query.toLowerCase();
    int index = 0;

    while (index < content.length) {
      final foundIndex = content.indexOf(searchQuery, index);
      if (foundIndex == -1) break;
      results.add(foundIndex);
      index = foundIndex + query.length;
    }

    setState(() {
      _results = results;
      _currentIndex = results.isEmpty ? -1 : 0;
    });

    if (results.isNotEmpty) {
      widget.onResultSelected(results[0]);
    }
  }

  void _next() {
    if (_results.isEmpty) return;
    setState(() {
      _currentIndex = (_currentIndex + 1) % _results.length;
    });
    widget.onResultSelected(_results[_currentIndex]);
  }

  void _previous() {
    if (_results.isEmpty) return;
    setState(() {
      _currentIndex = (_currentIndex - 1 + _results.length) % _results.length;
    });
    widget.onResultSelected(_results[_currentIndex]);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 16,
        right: 16,
        bottom: 16,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: '搜索...',
                filled: true,
                fillColor: Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: _results.isNotEmpty
                    ? Text('${_currentIndex + 1}/${_results.length}')
                    : null,
              ),
              onChanged: _search,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.arrow_upward),
            onPressed: _previous,
          ),
          IconButton(
            icon: const Icon(Icons.arrow_downward),
            onPressed: _next,
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: widget.onClose,
          ),
        ],
      ),
    );
  }
}
