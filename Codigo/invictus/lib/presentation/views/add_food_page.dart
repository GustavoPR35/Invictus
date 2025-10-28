import 'package:flutter/material.dart';
import 'package:invictus/core/models/selection_type.dart';
import 'package:invictus/presentation/views/searchselector_screen.dart';
import 'package:invictus/core/services/firestore_service.dart';

final foodService = FirestoreService();

class AddFoodPage extends StatelessWidget {
  AddFoodPage({super.key});

  void _openFoodSelector(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchSelectorPage(
          type: SelectionType.food,
          searchLogic: (query) => foodService.searchFoods(query),
          onItemSelected: (selectedItem) {
            print('Alimento selecionado: ${selectedItem.title}');
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Food"), centerTitle: true),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openFoodSelector(context),
        child: Icon(Icons.add),
      ),
    );
  }
}
