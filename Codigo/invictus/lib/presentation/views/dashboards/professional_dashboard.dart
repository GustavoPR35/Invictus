import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:invictus/core/enums/streak_type.dart';
import 'package:invictus/core/models/meal_log_item.dart';
import 'package:invictus/core/models/place_model.dart';
import 'package:invictus/core/models/workout_model.dart';
import 'package:invictus/presentation/viewmodels/dietas_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/fichas_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/location_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:invictus/presentation/widgets/food_list.dart';
import 'package:invictus/presentation/widgets/exercise_list.dart';

class ProfessionalDashboard extends StatefulWidget {
  const ProfessionalDashboard({super.key});

  @override
  State<ProfessionalDashboard> createState() => _ProfessionalDashboardState();
}

class _ProfessionalDashboardState extends State<ProfessionalDashboard> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Dashboard do Profissional',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    );
  }
}