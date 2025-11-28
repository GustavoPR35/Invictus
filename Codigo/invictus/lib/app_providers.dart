import 'package:invictus/core/services/chat_service.dart';
import 'package:invictus/core/services/daily_service.dart';
import 'package:invictus/core/services/dietas_service.dart';
import 'package:invictus/core/services/fichas_service.dart';
import 'package:invictus/core/services/firestore_service.dart';
import 'package:invictus/core/services/friends_service.dart';
import 'package:invictus/core/services/leaderboard_service.dart';
import 'package:invictus/core/services/location_service.dart';
import 'package:invictus/core/services/marketplace_service.dart';
import 'package:invictus/core/services/places_service.dart';
import 'package:invictus/presentation/managers/theme_manager.dart';
import 'package:invictus/presentation/viewmodels/dietas_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/fichas_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/friends_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/leaderboard_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/location_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/login_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/marketplace_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/onboarding_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/register_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

final List<SingleChildWidget> servicesProviders = [
  Provider<FirestoreService>(create: (_) => FirestoreService()),
  Provider<DailyService>(create: (_) => DailyService()),
  Provider<PlacesService>(create: (_) => PlacesService()),
  Provider<LocationService>(create: (_) => LocationService()),
  Provider<FriendsService>(create: (_) => FriendsService()),
  Provider<ChatService>(create: (_) => ChatService()),
  Provider<LeaderboardService>(
    create: (context) => LeaderboardService(context.read<FriendsService>()),
  ),
  Provider<FichasService>(
    create: (context) => FichasService(context.read<DailyService>()),
  ),
  Provider<DietasService>(
    create: (context) => DietasService(context.read<DailyService>()),
  ),
  Provider<MarketplaceService>(create: (_) => MarketplaceService()),
];

final List<SingleChildWidget> viewModelsProviders = [
  ChangeNotifierProvider<ThemeManager>(create: (_) => ThemeManager()),
  ChangeNotifierProvider<LoginViewModel>(create: (_) => LoginViewModel()),
  ChangeNotifierProvider<RegisterViewModel>(create: (_) => RegisterViewModel()),
  ChangeNotifierProvider<FriendsViewModel>(
    create: (context) => FriendsViewModel(context.read<FriendsService>()),
  ),
  ChangeNotifierProvider<LeaderboardViewModel>(
    create: (context) =>
        LeaderboardViewModel(context.read<LeaderboardService>()),
  ),
  ChangeNotifierProvider<UserViewModel>(
    create: (context) => UserViewModel(context.read<DailyService>()),
  ),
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
  ChangeNotifierProxyProvider<UserViewModel, MarketplaceViewModel>(
    create: (context) => MarketplaceViewModel(
      context.read<MarketplaceService>(),
      context.read<FichasService>(),
      context.read<DietasService>(),
      context.read<UserViewModel>(),
    ),
    update: (context, userViewModel, marketplaceViewModel) =>
        marketplaceViewModel!..updateUserViewModel(userViewModel),
  ),
];
