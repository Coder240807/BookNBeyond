import 'package:flutter_bloc/flutter_bloc.dart';

enum AppRole { traveller, vendor }

class SelectRoleCubit extends Cubit<AppRole?> {
  SelectRoleCubit() : super(null);

  void select(AppRole role) => emit(role);
}
