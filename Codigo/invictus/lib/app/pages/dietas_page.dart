import 'package:flutter/material.dart';
import 'package:invictus/app/pages/add_food_page.dart';
import 'package:invictus/presentation/widgets/week_calendar.dart';
import 'package:invictus/presentation/widgets/food_list.dart';
import 'package:invictus/core/models/food_item.dart';

class DietasPage extends StatelessWidget {
  @override
  const DietasPage({super.key});

  @override
  Widget build(BuildContext context) {
    const consumedCals = 1247;
    const totalCals = 2100;
    const carbs = 156;
    const protein = 87;
    const fats = 45;
    final textColor = Theme.of(context).colorScheme.surface;
    // Sample food data
    final List<FoodItem> breakfastFoods = [
      const FoodItem(
        name: 'Café da Manhã',
        quantity: 1,
        quantityType: 'xícara',
        kcalPerUnit: 5,
      ),
      const FoodItem(
        name: 'Pão Integral',
        quantity: 2,
        quantityType: 'fatias',
        kcalPerUnit: 69,
      ),
      const FoodItem(
        name: 'Leite Desnatado',
        quantity: 200,
        quantityType: 'ml',
        kcalPerUnit: 0.35,
      ),
      const FoodItem(
        name: 'Banana',
        quantity: 1,
        quantityType: 'unidade',
        kcalPerUnit: 105,
      ),
    ];

    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text("Dietas")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Week Calendar
            WeekCalendar(
              onDaySelected: (DateTime selectedDate) {
                // Handle day selection
              },
            ),
            // Existing content
            Container(
              padding: const EdgeInsets.all(16.0),
              margin: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromRGBO(181, 241, 98, 1),
                    Color.fromRGBO(16, 96, 124, 1),
                  ],
                ),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Column(
                children: [
                  // Total Calories
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          Text(
                            'Calorias Consumidas',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 20,
                            ),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '$consumedCals',
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 38,
                                ),
                              ),
                              Text(
                                '/',
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 20,
                                ),
                              ),

                              Text(
                                '$totalCals kcal',
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),

                      Container(
                        padding: EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: textColor, width: 2),
                        ),
                        child: Center(
                          child: Text(
                            '${(consumedCals / totalCals * 100).round()}%',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 24,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  // Macronutrient breakdown
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          Text(
                            '${carbs}g',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'Carboidratos',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            '${protein}g',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'Proteínas',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            '${fats}g',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'Gorduras',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            FilledButton(onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) {
                return AddFoodPage();
              },));
            }, child: Text("Adicionar comida")),
            SizedBox(height: 16.0,),
            // Food List
            FoodList(title: 'Café da Manhã', foods: breakfastFoods),
          ],
        ),
      ),
    );
  }
}
