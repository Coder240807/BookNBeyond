import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/core/navigation/navigation_bloc.dart';
import 'package:travel_app/core/navigation/navigation_event.dart';
import 'package:travel_app/core/navigation/navigation_state.dart';
import 'package:travel_app/core/widgets/bottom_nav_destination.dart';
import 'package:travel_app/core/widgets/pill_bottom_nav_bar.dart';

class MainNavShell extends StatelessWidget {
  const MainNavShell({required this.items, required this.pages, super.key});

  final List<BottomNavBar> items;
  final List<Widget> pages;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationBloc, NavigationState>(
      builder: (context, state) {
        final index = state.currentIndex.clamp(0, pages.length - 1);
        return Scaffold(
          extendBody: true,
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: KeyedSubtree(key: ValueKey<int>(index), child: pages[index]),
          ),
          bottomNavigationBar: PillBottomNavBar(
            items: items,
            currentIndex: index,
            onTap: (tappedIndex) {
              context.read<NavigationBloc>().add(
                NavigationTabSelected(tappedIndex),
              );
            },
          ),
        );
      },
    );
  }
}
