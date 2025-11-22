import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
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

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late List<WorkoutExerciseModel> exercises;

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

  void _handleExerciseStatusChanged(int index, ExerciseStatus newStatus) {
    setState(() {
      exercises[index].status = newStatus;
    });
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
    final List<MealLogItem> currentMealItems =
        dietasViewModel.currentMealItemsForQuickAccess;

    return Scaffold(
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20.0),
                  child: Container(
                    padding: EdgeInsets.all(8.0),
                    margin: const EdgeInsets.only(left: 16.0, right: 16.0),
                    width: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Olá, ${userViewModel.user!.nome}.",
                          style: TextStyle(
                            fontSize: 24.0,
                            color: greetingsFontColor,
                            letterSpacing: 2.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        CircleAvatar(
                          radius: 20,
                          backgroundImage: NetworkImage(
                            userViewModel.user!.profilePicUrl!,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 8.0),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20.0),
                  child: Container(
                    padding: EdgeInsets.all(16.0),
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
                          margin: const EdgeInsets.only(
                            left: 16.0,
                            right: 16.0,
                          ),
                          child: Text(
                            "Continue sua streak!",
                            style: TextStyle(
                              fontSize: 20.0,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(height: 10.0),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: WeeklyDaySelector(),
                        ),
                        SizedBox(height: 20.0),
                        Text(
                          "Calorias ingeridas:",
                          style: TextStyle(
                            fontSize: 16.0,
                            color: streakCardFontColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10.0),
                        CalorieProgressCircle(
                          objective: 2100.0,
                          progress: dietasViewModel.totalConsumedCalories,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 8.0),
                _buildNearbyGymsSection(context, locationViewModel),
                SizedBox(height: 16.0),
                if (!isDailyMode) ...[
                  FoodList(
                    title: 'Próxima Refeição: $currentMealTitle',
                    foods: currentMealItems, // Exemplo
                  ),
                  SizedBox(height: 16.0),
                ],
                SizedBox(height: 16.0),
                ExerciseList(
                  title: 'Exercícios de Hoje',
                  exercises: fichasViewModel.currentWorkoutExercises,
                  onExerciseTap: (exercise) {
                    // Handle exercise tap
                  },
                  onStatusChanged: _handleExerciseStatusChanged,
                ),
              ],
            ),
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

// 2. Transformado em StatefulWidget
class WeeklyDaySelector extends StatefulWidget {
  const WeeklyDaySelector({super.key});

  @override
  State<WeeklyDaySelector> createState() => _WeeklyDaySelectorState();
}

class _WeeklyDaySelectorState extends State<WeeklyDaySelector> {
  // 3. Variáveis de estado para guardar os dados da semana
  late List<DateTime> _weekDays;
  late DateTime _today;
  // Armazena o "amanhã" (sem a hora) para a lógica do 'isActive'
  late DateTime _tomorrowDateOnly;

  @override
  void initState() {
    super.initState();
    // 4. Calcula os dias da semana assim que o widget é criado
    _calculateWeekDays();
  }

  void _calculateWeekDays() {
    _today = DateTime.now();

    // Remove a informação de hora/minuto/segundo para comparações
    final todayDateOnly = DateTime(_today.year, _today.month, _today.day);
    _tomorrowDateOnly = todayDateOnly.add(const Duration(days: 1));

    // Lógica para encontrar o domingo da semana atual
    // O 'weekday' do Dart vai de 1 (Segunda) a 7 (Domingo).
    // Queremos que o dia 7 (Domingo) seja o 0, dia 1 (Segunda) seja 1, etc.
    // Usamos 'todayDateOnly.weekday % 7'
    // Ex: Domingo (7) -> 7 % 7 = 0. Subtrai 0 dias.
    // Ex: Segunda (1) -> 1 % 7 = 1. Subtrai 1 dia.
    // Ex: Sábado (6) -> 6 % 7 = 6. Subtrai 6 dias.
    final int daysToSubtract = todayDateOnly.weekday % 7;
    final DateTime startOfWeek = todayDateOnly.subtract(
      Duration(days: daysToSubtract),
    );

    // 5. Gera a lista dos 7 dias da semana, começando pelo domingo
    _weekDays = List.generate(
      7,
      (index) => startOfWeek.add(Duration(days: index)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 6. Mapeia a lista de datas para a lista de widgets _DayItem
          ..._weekDays.map((date) {
            // 7. 'isActive' é verdadeiro se a data for ANTES de amanhã
            // Isso cobre "hoje" e todos os dias passados.
            final bool isActive = date.isBefore(_tomorrowDateOnly);

            // 8. Pega a primeira letra do dia da semana (ex: 'D', 'S', 'T'...)
            // Usamos 'pt_BR' para garantir que Domingo seja 'D'
            final String dayLetter = DateFormat(
              'E',
              'pt_BR',
            ).format(date)[0].toUpperCase();

            // 9. Pega o número do dia
            final String dayNumber = date.day.toString();

            return _DayItem(
              dayLetter: dayLetter,
              dayNumber: dayNumber,
              isActive: isActive,
            );
          }), // Converte o mapa em uma lista de widgets
        ],
      ),
    );
  }
}

// O widget _DayItem permanece exatamente o mesmo,
// pois ele já estava pronto para receber dados dinâmicos.
class _DayItem extends StatelessWidget {
  final String dayLetter;
  final String dayNumber;
  final bool isActive;

  const _DayItem({
    required this.dayLetter,
    required this.dayNumber,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final fontColor = Theme.of(context).colorScheme.surfaceTint;
    final dayLetterStyle = TextStyle(
      color: fontColor,
      fontWeight: FontWeight.bold,
      fontSize: 16,
    );

    final numberStyle = TextStyle(
      color: isActive
          ? Theme.of(context).textTheme.bodyLarge?.color
          : Colors.grey.shade400,
      fontWeight: FontWeight.bold,
      fontSize: 16,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(dayLetter, style: dayLetterStyle),
        const SizedBox(height: 8),
        isActive
            ? _buildActiveCircle(numberStyle, context)
            : _buildInactiveCircle(numberStyle),
      ],
    );
  }

  Widget _buildActiveCircle(TextStyle style, BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            Color(0xFFE53935), // Vermelho
            Color(0xFFFDD835), // Amarelo
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      padding: const EdgeInsets.all(2.5),
      child: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        child: Text(dayNumber, style: style),
      ),
    );
  }

  Widget _buildInactiveCircle(TextStyle style) {
    return SizedBox(
      width: 44,
      height: 44,
      child: CircleAvatar(
        backgroundColor: Colors.grey.shade800,
        child: Text(dayNumber, style: style),
      ),
    );
  }
}
