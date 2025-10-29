import 'package:flutter/material.dart';
import 'package:invictus/core/models/food_item.dart';

class FoodList extends StatelessWidget {
  final List<FoodItem> foods;
  final String title;

  const FoodList({super.key, required this.foods, this.title = 'Alimentos'});

  @override
  Widget build(BuildContext context) {
    final backgroundColor = Theme.of(context).colorScheme.surfaceContainerHighest;
    final addButtonColor = Theme.of(context).colorScheme.onPrimary;
    final borderColor = Theme.of(context).colorScheme.surfaceContainerLowest;

    return Container(
      margin: const EdgeInsets.only(left: 16.0, right: 16.0),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12.0),
        border: BoxBorder.all(
          color: borderColor,
          style: BorderStyle.solid,
          width: 2.0
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12.0),
                topRight: Radius.circular(12.0),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    iconSwitch(title),
                    SizedBox(width: 12.0,),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () {},
                  icon: Icon(Icons.add, color: addButtonColor),
                ),
              ],
            ),
          ),
          Divider(
            height: 2.0,
            color: Colors.grey.withValues(alpha: 0.5),
          ),
          // Food items list
          foods.isEmpty
              ? Container(
                  padding: const EdgeInsets.all(32.0),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.no_food, size: 48, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text(
                          'Nenhum alimento adicionado',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: foods.length,
                  itemBuilder: (context, index) {
                    final food = foods[index];
                    return _FoodListItem(food: food);
                  },
                ),
        ],
      ),
    );
  }
}

class _FoodListItem extends StatelessWidget {
  final FoodItem food;

  const _FoodListItem({required this.food});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          // Food icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _getFoodColor(food.name),
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Icon(Icons.restaurant_menu, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          // Food details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      "${food.quantityDisplay} - ",
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    Text(
                      food.kcalDisplay,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Three dots menu button
          IconButton(
            onPressed: () {
              _showFoodOptions(context, food);
            },
            icon: Icon(Icons.more_vert, color: Colors.grey[600]),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Color _getFoodColor(String foodName) {
    // Simple color assignment based on food name
    final colors = [
      Colors.orange,
      Colors.green,
      Colors.blue,
      Colors.red,
      Colors.purple,
      Colors.teal,
      Colors.amber,
      Colors.indigo,
    ];
    return colors[foodName.hashCode % colors.length];
  }

  void _showFoodOptions(BuildContext context, FoodItem food) {}
}

Icon iconSwitch(String title) {
  if (title.contains("Café da Manhã")) {
    return Icon(Icons.sunny);
  } else if (title.contains("Almoço")) {
    return Icon(Icons.sunny);
  } else if (title.contains("Lanche")) {
    return Icon(Icons.cookie);
  } else if (title.contains("Jantar")) {
    return Icon(Icons.nightlight);
  } else {
    return Icon(Icons.question_mark);
  }
}

