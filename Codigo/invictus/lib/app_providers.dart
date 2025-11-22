import 'package:invictus/core/services/dietas_service.dart';
import 'package:invictus/core/services/fichas_service.dart';
import 'package:invictus/core/services/firestore_service.dart';
import 'package:invictus/core/services/location_service.dart';
import 'package:invictus/core/services/places_service.dart';
import 'package:invictus/presentation/managers/theme_manager.dart';
import 'package:invictus/presentation/viewmodels/dietas_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/fichas_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/location_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/login_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/onboarding_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/register_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

final List<SingleChildWidget> servicesProviders = [
  Provider<FirestoreService>(create: (_) => FirestoreService()),
  Provider<FichasService>(create: (_) => FichasService()),
  Provider<DietasService>(create: (_) => DietasService()),
  Provider<PlacesService>(create: (_) => PlacesService()),
  Provider<LocationService>(create: (_) => LocationService()),
];

final List<SingleChildWidget> viewModelsProviders = [
  ChangeNotifierProvider<ThemeManager>(create: (_) => ThemeManager()),
  ChangeNotifierProvider<UserViewModel>(create: (_) => UserViewModel()),
  ChangeNotifierProvider<LoginViewModel>(create: (_) => LoginViewModel()),
  ChangeNotifierProvider<RegisterViewModel>(create: (_) => RegisterViewModel()),
  ChangeNotifierProvider<LocationViewModel>(
    create: (context) => LocationViewModel(
      context.read<LocationService>(),
      context.read<PlacesService>(),
    ),
  ),
  ChangeNotifierProxyProvider<UserViewModel, OnboardingViewModel>(
    create: (context) => OnboardingViewModel(
      context.read<UserViewModel>(), // Injeta o UserViewModel
    ),
    update: (context, userViewModel, onboardingViewModel) =>
        onboardingViewModel!..updateUserViewModel(userViewModel),
  ),
  ChangeNotifierProxyProvider<UserViewModel, DietasViewModel>(
    create: (context) => DietasViewModel(
      context.read<DietasService>(),
      context.read<UserViewModel>(),
    ),
    update: (context, userViewModel, dietasViewModel) =>
        dietasViewModel!..updateUserViewModel(userViewModel),
  ),
  ChangeNotifierProxyProvider<UserViewModel, FichasViewModel>(
    create: (context) => FichasViewModel(
      context.read<FichasService>(),
      context.read<UserViewModel>(),
    ),
    update: (context, userViewModel, fichasViewModel) =>
        fichasViewModel!..updateUserViewModel(userViewModel),
  ),
];
