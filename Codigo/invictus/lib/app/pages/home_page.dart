import 'package:flutter/material.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/dashboards/user_dashboard.dart';
import 'package:invictus/presentation/widgets/home_app_bar_title.dart';
import 'package:provider/provider.dart';
import 'package:invictus/presentation/views/dashboards/professional_dashboard.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final userViewModel = context.watch<UserViewModel>();
    return Scaffold(
      appBar: AppBar(title: const HomeAppBarTitle(), centerTitle: true),
      body: userViewModel.currentDashboardMode == DashboardMode.personal
          ? const UserDashboard()
          : const ProfessionalDashboard(),
    );
  }
}
