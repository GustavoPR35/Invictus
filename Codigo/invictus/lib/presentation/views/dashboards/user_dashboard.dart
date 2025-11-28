import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:invictus/core/enums/streak_type.dart';
import 'package:invictus/core/models/meal_log_item.dart';
import 'package:invictus/core/models/place_model.dart';
import 'package:invictus/core/models/user_model.dart' as UserModel;
import 'package:invictus/core/models/workout_model.dart';
import 'package:invictus/presentation/viewmodels/dietas_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/fichas_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/location_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:invictus/presentation/widgets/food_list.dart';
import 'package:invictus/presentation/widgets/exercise_list.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  late List<WorkoutExerciseModel> exercises;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
  }

  Widget _buildGymListSkeleton(BuildContext context) {
    final theme = Theme.of(context);
    final shimmerBaseColor = theme.colorScheme.surfaceContainerLowest;
    final shimmerHighlightColor = theme.colorScheme.surface;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20.0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Shimmer.fromColors(
            baseColor: shimmerBaseColor,
            highlightColor: shimmerHighlightColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 150,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 3,
                    itemBuilder: (context, index) {
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: Container(
                          width: 200,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(height: 80, color: Colors.white),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Container(
                                  width: 150,
                                  height: 16,
                                  color: Colors.white,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                ),
                                child: Container(
                                  width: 100,
                                  height: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(child: Container(color: Colors.black.withAlpha(10))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: DynamicLoadingText(),
          ),
        ],
      ),
    );
  }

  Widget _buildNearbyGymsSection(
    BuildContext context,
    LocationViewModel viewModel,
  ) {
    if (viewModel.isLoading) {
      return _buildGymListSkeleton(context);
    }
    if (viewModel.permissionGranted) {
      return _buildGymList(context, viewModel.nearbyGyms);
    }
    return _buildPermissionButton(context, viewModel);
  }

  Widget _buildPermissionButton(
    BuildContext context,
    LocationViewModel viewModel,
  ) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        children: [
          Icon(
            Icons.location_on_outlined,
            size: 48,
            color: theme.colorScheme.primary,
          ),
          SizedBox(height: 12),
          Text(
            'Encontre locais fitness perto de você',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'Conceda permissão para ver academias, centros de treino e mais.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          if (viewModel.errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(
                viewModel.errorMessage,
                style: TextStyle(color: theme.colorScheme.error),
                textAlign: TextAlign.center,
              ),
            ),
          FilledButton(
            style: ButtonStyle(
              backgroundColor: WidgetStatePropertyAll(
                theme.colorScheme.surface,
              ),
            ),
            onPressed: () {
              viewModel.findNearbyPlaces();
            },
            child: Text(
              'Verificar academias próximas',
              style: TextStyle(color: theme.colorScheme.secondary),
            ),
          ),

          if (viewModel.showOpenAppSettingsButton)
            TextButton(
              onPressed: () {
                Geolocator.openAppSettings();
              },
              child: Text(
                'Abrir Configurações',
                style: TextStyle(color: theme.colorScheme.secondary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGymList(BuildContext context, List<PlaceModel> gyms) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 12),
        Container(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: gyms.length,
            itemBuilder: (context, index) {
              final place = gyms[index];
              Widget imageWidget;
              if (place.photoUrl != null) {
                imageWidget = Image.network(
                  place.photoUrl!,
                  height: 80,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    return progress == null
                        ? child
                        : Center(child: CircularProgressIndicator());
                  },
                );
              } else {
                imageWidget = Container(
                  height: 80,
                  color: Colors.grey[300],
                  child: Center(child: Icon(Icons.fitness_center)),
                );
              }
              return Card(
                elevation: 3,
                clipBehavior: Clip.antiAlias,
                child: Container(
                  width: 200,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      imageWidget,
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                        child: Text(
                          place.name,
                          style: TextStyle(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          '${place.distanceInKm} • ${place.vicinity}',
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final streakCardFontColor = Theme.of(
      context,
    ).colorScheme.onTertiaryFixedVariant;
    final gradientTop = Theme.of(context).colorScheme.surfaceBright;
    final gradientBottom = Theme.of(context).colorScheme.surfaceDim;
    final greetingsFontColor = Theme.of(context).colorScheme.onPrimary;
    final userViewModel = context.watch<UserViewModel>();
    final dietasViewModel = context.watch<DietasViewModel>();
    final fichasViewModel = context.watch<FichasViewModel>();
    final locationViewModel = context.watch<LocationViewModel>();
    final bool isDailyMode = dietasViewModel.isDailyLogMode;
    final String currentMealTitle = dietasViewModel.currentMealDisplayName;
    final dynamic rawDias = userViewModel.user!.diasAtividade;
    List<String> diasTreino = [];
    if (rawDias is Set) {
      diasTreino = rawDias.map((e) => e.toString()).toList();
    } else if (rawDias is List) {
      diasTreino = rawDias.map((e) => e.toString()).toList();
    }

    @override
    void initState() {
      super.initState();
      dietasViewModel.selectDiet(dietasViewModel.selectedDiet);
    }

    final List<MealLogItem> plannedMealItems = dietasViewModel
        .getPlannedItemsForCategory(dietasViewModel.currentMealCategoryKey);

    return SingleChildScrollView(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(0.0),
          child: Column(
            children: [
              // 1. Cabeçalho de Saudação
              ClipRRect(
                borderRadius: BorderRadius.circular(20.0),
                child: Container(
                  padding: const EdgeInsets.all(8.0),
                  margin: const EdgeInsets.symmetric(horizontal: 16.0),
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "Olá, ${userViewModel.user?.nome ?? 'Usuário'}.",
                          style: TextStyle(
                            fontSize: 28.0,
                            color: greetingsFontColor,
                            letterSpacing: 2.0,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 16),
                      CircleAvatar(
                        radius: 20,
                        backgroundImage: NetworkImage(
                          userViewModel.user?.profilePicUrl ?? '',
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 8.0),

              // 2. Card de Streak e Calorias
              ClipRRect(
                borderRadius: BorderRadius.circular(20.0),
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 16.0),
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.0),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [gradientTop, gradientBottom],
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: const Text(
                          "Continue sua streak!",
                          style: TextStyle(fontSize: 20.0, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: WeeklyDaySelector(
                          selectedDate: _selectedDate,
                          userWorkoutDays: diasTreino,
                          onDateSelected: (newDate) {
                            setState(() {
                              _selectedDate = newDate;
                              // Atualizar logs se necessário
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      Text(
                        "Calorias ingeridas:",
                        style: TextStyle(
                          fontSize: 16.0,
                          color: streakCardFontColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      CalorieProgressCircle(
                        objective: (userViewModel.user?.metaCalorica ?? 2000)
                            .toDouble(),
                        progress: dietasViewModel.totalConsumedCalories,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16.0),

              // 3. Academias Próximas
              _buildNearbyGymsSection(context, locationViewModel),

              const SizedBox(height: 16.0),

              // 4. Próxima Refeição (Opcional)
              if (!isDailyMode) ...[
                FoodList(
                  title: 'Próxima Refeição: $currentMealTitle',
                  foods: plannedMealItems,
                  isDashboard: true,
                ),
                const SizedBox(height: 16.0),
              ],

              // 5. Exercícios de Hoje
              ExerciseList(
                title: 'Exercícios de Hoje',
                exercises: fichasViewModel.currentWorkoutExercises,
                onItemDetails: (exercise) {
                  // Handle tap
                },
                // Para a Home, talvez você não queira permitir edição/status
                onStatusChanged: null,
                isDashboard: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DynamicLoadingText extends StatefulWidget {
  final List<String> messages;
  final Duration duration;

  const DynamicLoadingText({
    Key? key,
    this.messages = const [
      "Procurando centros de treinamento próximos...",
      "Quase lá, campeão!",
      "Calculando as melhores rotas...",
    ],
    this.duration = const Duration(seconds: 4),
  }) : super(key: key);
  @override
  _DynamicLoadingTextState createState() => _DynamicLoadingTextState();
}

class _DynamicLoadingTextState extends State<DynamicLoadingText> {
  Timer? _timer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.duration, (timer) {
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % widget.messages.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: Text(
        widget.messages[_currentIndex],
        key: ValueKey<int>(_currentIndex),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(blurRadius: 4.0, color: Colors.black.withAlpha(127)),
          ],
        ),
      ),
    );
  }
}

class CalorieProgressCircle extends StatefulWidget {
  const CalorieProgressCircle({
    super.key,
    required this.objective,
    required this.progress,
  });

  final double objective;
  final double progress;

  @override
  State<CalorieProgressCircle> createState() => _CalorieProgressCircleState();
}

class _CalorieProgressCircleState extends State<CalorieProgressCircle> {
  @override
  Widget build(BuildContext context) {
    final ringFontColor = Theme.of(context).colorScheme.tertiaryFixed;
    final ringLeftProgressColor = Theme.of(
      context,
    ).colorScheme.onInverseSurface;
    final ringBackgroundColor = Theme.of(context).colorScheme.inversePrimary;
    return Container(
      width: 150.0,
      height: 150.0,
      padding: EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: ringBackgroundColor,
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CircularProgressIndicator(
              value: 1,
              strokeWidth: 8.0,
              valueColor: AlwaysStoppedAnimation<Color>(ringLeftProgressColor),
            ),
          ),
          Positioned.fill(
            child: CircularProgressIndicator(
              value: widget.progress / widget.objective,
              strokeWidth: 8.0,
              valueColor: AlwaysStoppedAnimation<Color>(ringFontColor),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "${widget.progress.toInt()}",
                style: TextStyle(
                  fontSize: 30.0,
                  color: ringFontColor,
                  fontWeight: FontWeight.w600,
                ),
              ), // Ajuste o valor conforme necessário
              Text(
                "kcal",
                style: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                  color: ringFontColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class WeeklyDaySelector extends StatefulWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;
  final List<String> userWorkoutDays;
  const WeeklyDaySelector({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    this.userWorkoutDays = const [],
  });
  @override
  State<WeeklyDaySelector> createState() => _WeeklyDaySelectorState();
}

class _WeeklyDaySelectorState extends State<WeeklyDaySelector> {
  late List<DateTime> _weekDays;
  late DateTime _today;

  @override
  void initState() {
    super.initState();
    _calculateWeekDays();
  }

  bool _isStreakDay(DateTime date) {
    // TO-DO:
    // dias de streak, ofensiva
    return false;
  }

  void _calculateWeekDays() {
    _today = DateTime.now();
    final todayDateOnly = DateTime(_today.year, _today.month, _today.day);
    final int daysToSubtract = todayDateOnly.weekday % 7;
    final DateTime startOfWeek = todayDateOnly.subtract(
      Duration(days: daysToSubtract),
    );
    _weekDays = List.generate(
      7,
      (index) => startOfWeek.add(Duration(days: index)),
    );
  }

  bool _isWorkoutDay(DateTime date) {
    String weekDayName = DateFormat('E', 'pt_BR').format(date);
    weekDayName = weekDayName.replaceAll('.', '').toUpperCase();
    weekDayName = weekDayName.replaceAll('Á', 'A').replaceAll('ADO', '');
    return widget.userWorkoutDays.contains(weekDayName);
  }

  @override
  Widget build(BuildContext context) {
    final userViewModel = Provider.of<UserViewModel>(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ..._weekDays.map((date) {
            final bool isToday = DateUtils.isSameDay(date, _today);
            final bool isWorkoutDay = _isWorkoutDay(date);
            final bool hasStreak = _isStreakDay(date);
            final StreakType type = userViewModel.getStreakForDate(date);
            final String dayLetter = DateFormat(
              'E',
              'pt_BR',
            ).format(date)[0].toUpperCase();
            final String dayNumber = date.day.toString();

            return GestureDetector(
              onTap: () => widget.onDateSelected(date),
              child: _DayItem(
                dayLetter: dayLetter,
                dayNumber: dayNumber,
                streakType: type,
                isToday: isToday,
                isWorkoutDay: isWorkoutDay,
                hasStreak: hasStreak,
              ),
            );
          }), // Converte o mapa em uma lista de widgets
        ],
      ),
    );
  }
}

class _DayItem extends StatelessWidget {
  final StreakType streakType;
  final String dayLetter;
  final String dayNumber;
  final bool isToday;
  final bool isWorkoutDay;
  final bool hasStreak;

  const _DayItem({
    required this.streakType,
    required this.dayLetter,
    required this.dayNumber,
    required this.isToday,
    required this.isWorkoutDay,
    required this.hasStreak,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color textColor;
    BoxDecoration? decoration;
    FontWeight numberWeight = FontWeight.normal;
    if (streakType != StreakType.none) {
      Color streakColor;
      switch (streakType) {
        case StreakType.golden:
          streakColor = const Color(0xFFFFD700);
          break;
        case StreakType.diet:
          streakColor = Colors.green;
          break;
        case StreakType.workout:
          streakColor = Colors.orange;
          break;
        case StreakType.none:
          streakColor = Colors.transparent;
      }
      textColor = (streakType == StreakType.golden)
          ? Colors.black
          : Colors.white;
      decoration = BoxDecoration(
        color: streakColor,
        shape: BoxShape.circle,
        boxShadow: [
          if (streakType == StreakType.golden)
            BoxShadow(
              color: Colors.orange.withAlpha(127),
              blurRadius: 6,
              spreadRadius: 1,
            ),
        ],
      );
      numberWeight = FontWeight.bold;
    }
    // } else if (hasStreak) {
    //   textColor = Colors.white;
    //   decoration = BoxDecoration(
    //     color: Colors.green,
    //     shape: BoxShape.circle,
    //     boxShadow: [
    //       BoxShadow(
    //         color: Colors.green.withAlpha(120),
    //         blurRadius: 4,
    //         offset: Offset(0, 2),
    //       ),
    //     ],
    //   );
    //   numberWeight = FontWeight.bold;
    // }
    else if (isToday) {
      textColor = theme.colorScheme.onPrimary;
      decoration = BoxDecoration(
        color: theme.colorScheme.surface,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withAlpha(80),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      );
      numberWeight = FontWeight.bold;
    } else {
      textColor = theme.colorScheme.onSurface;
      decoration = null;
    }
    final Color letterColor = isWorkoutDay
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface.withAlpha(127);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          dayLetter,
          style: TextStyle(
            color: letterColor,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 40,
          height: 40,
          decoration: decoration,
          alignment: Alignment.center,
          child: Text(
            dayNumber,
            style: TextStyle(
              color: textColor,
              fontWeight: numberWeight,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(height: 4),
        if (isWorkoutDay && !hasStreak)
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: theme.colorScheme.onPrimary,
              shape: BoxShape.circle,
            ),
          )
        else
          const SizedBox(height: 5),
      ],
    );
  }

  // Widget _buildActiveCircle(TextStyle style, BuildContext context) {
  //   return Container(
  //     width: 44,
  //     height: 44,
  //     decoration: const BoxDecoration(
  //       shape: BoxShape.circle,
  //       gradient: LinearGradient(
  //         colors: [
  //           Color(0xFFE53935), // Vermelho
  //           Color(0xFFFDD835), // Amarelo
  //         ],
  //         begin: Alignment.topCenter,
  //         end: Alignment.bottomCenter,
  //       ),
  //     ),
  //     padding: const EdgeInsets.all(2.5),
  //     child: CircleAvatar(
  //       backgroundColor: Theme.of(context).colorScheme.surface,
  //       child: Text(dayNumber, style: style),
  //     ),
  //   );
  // }

  // Widget _buildInactiveCircle(TextStyle style) {
  //   return SizedBox(
  //     width: 44,
  //     height: 44,
  //     child: CircleAvatar(
  //       backgroundColor: Colors.grey.shade800,
  //       child: Text(dayNumber, style: style),
  //     ),
  //   );
  // }
}
