import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/category/category_repository.dart';
import '../bloc/home_bloc.dart';
import 'home_view.dart';

class HomePage extends StatelessWidget {
  final CategoryRepository? categoryRepository;
  final HomeBloc? homeBloc;

  const HomePage({
    super.key,
    this.categoryRepository,
    this.homeBloc,
  });

  @override
  Widget build(BuildContext context) {
    if (homeBloc != null) {
      return BlocProvider<HomeBloc>.value(
        value: homeBloc!,
        child: const HomeView(),
      );
    }
    return BlocProvider<HomeBloc>(
      create: (_) => HomeBloc(categoryRepository: categoryRepository),
      child: const HomeView(),
    );
  }
}
