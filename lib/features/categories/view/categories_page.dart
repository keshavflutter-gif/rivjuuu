import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/categories_bloc.dart';
import 'categories_view.dart';

class CategoriesPage extends StatelessWidget {
  final bool showBottomNav;

  const CategoriesPage({super.key, this.showBottomNav = true});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CategoriesBloc(),
      child: CategoriesView(showBottomNav: showBottomNav),
    );
  }
}

