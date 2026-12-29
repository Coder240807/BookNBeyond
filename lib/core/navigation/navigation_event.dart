import 'package:equatable/equatable.dart';

sealed class NavigationEvent extends Equatable {
  const NavigationEvent();
}

final class NavigationTabSelected extends NavigationEvent {
  const NavigationTabSelected(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}
