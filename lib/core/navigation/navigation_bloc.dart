import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/core/navigation/navigation_event.dart';
import 'package:travel_app/core/navigation/navigation_state.dart';

class NavigationBloc extends Bloc<NavigationEvent, NavigationState> {
  NavigationBloc({this.tabCount = 4, int initialIndex = 0})
    : super(NavigationState(currentIndex: initialIndex)) {
    on<NavigationTabSelected>(_onTabSelected);
  }

  final int tabCount;

  void _onTabSelected(
    NavigationTabSelected event,
    Emitter<NavigationState> emit,
  ) {
    if (event.index < 0 || event.index >= tabCount) return;
    if (event.index == state.currentIndex) return;

    emit(state.copyWith(currentIndex: event.index));
  }
}
