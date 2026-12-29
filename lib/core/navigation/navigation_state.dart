import 'package:equatable/equatable.dart';

class NavigationState extends Equatable {
  const NavigationState({required this.currentIndex});

  final int currentIndex;

  NavigationState copyWith({int? currentIndex}) {
    return NavigationState(currentIndex: currentIndex ?? this.currentIndex);
  }

  @override
  List<Object?> get props => [currentIndex];
}
