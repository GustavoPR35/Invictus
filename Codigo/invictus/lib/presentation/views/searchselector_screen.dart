import 'dart:async';
import 'package:flutter/material.dart';
import 'package:invictus/core/models/selectable_item.dart';
import 'package:invictus/core/models/selection_type.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchSelectorPage extends StatefulWidget {
  final SelectionType type;
  final Function(SelectableItem item) onItemSelected;
  final Future<List<SelectableItem>> Function(String query) searchLogic;
  final List<SelectableItem> recentItems;
  const SearchSelectorPage({
    Key? key,
    required this.type,
    required this.onItemSelected,
    required this.searchLogic,
    this.recentItems = const [],
  }) : super(key: key);

  @override
  _SearchSelectorPageState createState() => _SearchSelectorPageState();
}

class _SearchSelectorPageState extends State<SearchSelectorPage> {
  final TextEditingController _searchController = TextEditingController();
  List<SelectableItem> _results = [];
  bool _isLoading = false;
  Timer? _debouncer;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _performSearch(_searchController.text);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debouncer?.cancel();
    super.dispose();
  }

  // metodo para nao sair dando request a cada mudanca no input
  _onSearchChanged() {
    if (_debouncer?.isActive ?? false) _debouncer!.cancel();
    _debouncer = Timer(const Duration(milliseconds: 500), () {
      _performSearch(_searchController.text);
    });
  }

  // metodo para fazer uma query pro banco de dados passando o input
  void _performSearch(String query) async {
    try {
      final results = await widget.searchLogic(query);
      setState(() {
        _results = results;
        _isLoading = false;
      });
    } catch (e) {
      print('!!!!!!!!!!!!!! ERRO NO SEARCH SELECTOR PAGE !!!!!!!!!!!!!!');
      print(e.toString());
      setState(() {
        _isLoading = false;
        _results = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isSearching = _searchController.text.isNotEmpty;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.type == SelectionType.food
              ? 'Selecionar Alimento'
              : 'Selecionar Exercício',
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Buscar...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                filled: true,
              ),
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isSearching && !_isLoading) _buildRecents(),
          if (!isSearching && !_isLoading && _results.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: Text(
                widget.type == SelectionType.food
                    ? 'Todos os Alimentos'
                    : 'Todos os Exercícios',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: theme.textTheme.bodyLarge!.color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  // metodo para fazer a lista de itens recem selecionados atraves do sharedpreferences
  Widget _buildRecents() {
    if (widget.recentItems.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    const int maxTitleLength =
        12; //limitar o numero max do titulo pra nao explodir container
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Text(
            'Recentes',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: theme.textTheme.bodyLarge!.color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            itemCount: widget.recentItems.length,
            itemBuilder: (context, index) {
              final item = widget.recentItems[index];
              String displayTitle = item.title;
              if (displayTitle.length > maxTitleLength) {
                displayTitle =
                    "${displayTitle.substring(0, maxTitleLength)}...";
              }
              return SizedBox(
                width: 150,
                child: Card(
                  color: theme.navigationBarTheme.backgroundColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      widget.onItemSelected(item);
                      Navigator.of(context).pop();
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history, size: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: Text(
                            displayTitle,
                            textAlign: TextAlign.start,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: theme.textTheme.bodyLarge!.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // metodo para construir os itens atraves da query do banco de dados
  Widget _buildResults() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (_results.isEmpty && _searchController.text.isNotEmpty) {
      return Center(child: Text('Nenhum resultado encontrado.'));
    }

    final theme = Theme.of(context);

    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final item = _results[index];
        return Card(
          color: theme.navigationBarTheme.backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          margin: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 5.0),
          child: ListTile(
            title: Text(
              item.title,
              style: TextStyle(
                color: theme.textTheme.bodyLarge!.color,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: item.subtitle != null
                ? Text(
                    item.subtitle!,
                    style: TextStyle(color: theme.textTheme.bodyLarge!.color),
                  )
                : null,
            trailing: Icon(
              Icons.chevron_right,
              color: theme.textTheme.bodyLarge!.color,
            ),
            onTap: () async {
              widget.onItemSelected(item);
              final prefs = await SharedPreferences.getInstance();
              final String listKey = widget.type == SelectionType.food
                  ? 'recent_food_ids'
                  : 'recent_exercise_ids';
              List<String> recentIds = prefs.getStringList(listKey) ?? [];
              recentIds.remove(item.id);
              recentIds.insert(0, item.id);
              if (recentIds.length > 10) {
                recentIds = recentIds.sublist(0, 10);
              }
              await prefs.setStringList(listKey, recentIds);
              Navigator.of(context).pop();
            },
          ),
        );
      },
    );
  }
}
