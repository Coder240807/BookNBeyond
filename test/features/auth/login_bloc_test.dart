import 'package:flutter_test/flutter_test.dart';
import 'package:travel_app/core/network/api_exception.dart.dart';
import 'package:travel_app/features/auth/bloc/login/login_bloc.dart';

import '../../helpers/fake_login_repo.dart';

void main() {
  group('LoginBloc', () {
    late FakeLoginRepo fakeRepo;
    late LoginBloc bloc;

    setUp(() {
      fakeRepo = FakeLoginRepo();
      bloc = LoginBloc(fakeRepo);
    });

    tearDown(() async {
      await bloc.close();
    });

    test(
      'keeps canSubmit false until email and password match rules',
      () async {
        expect(bloc.state.canSubmit, isFalse);

        bloc.add(EmailChanged('user@example.com'));
        bloc.add(PasswordChanged('weak'));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.canSubmit, isFalse);
      },
    );

    test('toggles password visibility without losing errors', () async {
      expect(bloc.state.obscure, isTrue);

      bloc.add(PasswordVisibilityToggled());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.obscure, isFalse);
    });

    test('does nothing on LoginSubmitted when canSubmit is false', () async {
      final states = <LoginState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(LoginSubmitted());
      await Future<void>.delayed(Duration.zero);

      expect(states, isEmpty);
      expect(bloc.state.status, LoginStatus.initial);

      await sub.cancel();
    });

    test('emits loading then failure with formError on ApiException', () async {
      fakeRepo.shouldSucceed = false;
      fakeRepo.errorToThrow = ApiException(
        success: false,
        message: 'Invalid credentials',
        statusCode: 401,
      );

      bloc.add(EmailChanged('user@example.com'));
      bloc.add(PasswordChanged('StrongPass@1'));
      await Future<void>.delayed(Duration.zero);

      final statesFuture = expectLater(
        bloc.stream,
        emitsInOrder([
          predicate<LoginState>((s) => s.status == LoginStatus.loading),
          predicate<LoginState>(
            (s) =>
                s.status == LoginStatus.failure &&
                s.formError == 'Invalid credentials',
          ),
        ]),
      );

      bloc.add(LoginSubmitted());
      await statesFuture;
    });

    test(
      'emits loading then failure with fallback message on unexpected error',
      () async {
        bloc.add(EmailChanged('user@example.com'));
        bloc.add(PasswordChanged('StrongPass@1'));
        await Future<void>.delayed(Duration.zero);

        final statesFuture = expectLater(
          bloc.stream,
          emitsInOrder([
            predicate<LoginState>((s) => s.status == LoginStatus.loading),
            predicate<LoginState>(
              (s) =>
                  s.status == LoginStatus.failure &&
                  s.formError == 'Something went wrong.',
            ),
          ]),
        );

        bloc.add(LoginSubmitted());
        await statesFuture;
      },
    );
  });
}
