import 'dart:async';
import 'package:flutter/material.dart';
import 'package:invictus/core/models/selectable_item.dart';
import 'package:invictus/core/models/selection_type.dart';

class SearchSelectorPage extends StatefulWidget {
  final SelectionType type;
  final Function(SelectableItem item) onItemSelected;
  final Future<List<SelectableItem>> Function(String query) searchLogic;

  const SearchSelectorPage({
    Key? key,
    required this.type,
    required this.onItemSelected,
    required this.searchLogic,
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
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debouncer?.cancel();
    super.dispose();
  }

  _onSearchChanged() {
    if (_debouncer?.isActive ?? false) _debouncer!.cancel();
    _debouncer = Timer(const Duration(milliseconds: 500), () {
      _performSearch(_searchController.text);
    });
  }

  void _performSearch(String query) async {
    try {
      // <--- ADICIONE O TRY
      print('DEBUG PAGE: Chamando searchLogic com "$query"');
      final results = await widget.searchLogic(query);

      print(
        'DEBUG PAGE: Recebido ${results.length} resultados do serviço.',
      ); // <--- DEBUG 6

      setState(() {
        _results = results;
        _isLoading = false;
      });
    } catch (e) {
      // <--- ADICIONE O CATCH
      print('!!!!!!!!!!!!!! ERRO NO SEARCH SELECTOR PAGE !!!!!!!!!!!!!!');
      print(e.toString());
      setState(() {
        _isLoading = false;
        _results = []; // Limpa os resultados em caso de erro
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
      body: _buildResults(),
    );
  }

  Widget _buildResults() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (_results.isEmpty && _searchController.text.isNotEmpty) {
      return Center(child: Text('Nenhum resultado encontrado.'));
    }

    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final item = _results[index];
        return ListTile(
          title: Text(item.title),
          subtitle: item.subtitle != null ? Text(item.subtitle!) : null,
          onTap: () {
            // 1. CHAMA O CALLBACK com o item selecionado
            widget.onItemSelected(item);
            // 2. FECHA a página de seleção
            Navigator.of(context).pop();
          },
        );
      },
    );
  }
}
