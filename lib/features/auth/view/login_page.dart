import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:travel_app/app/app_routes.dart';
import 'package:travel_app/core/network/api_exception.dart.dart';
import 'package:travel_app/core/theme/app_assets.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';
import 'package:travel_app/features/auth/bloc/login/login_bloc.dart';
import 'package:travel_app/features/auth/data/auth_repository.dart';
import 'package:travel_app/features/auth/validators/validators.dart';
import 'package:travel_app/features/auth/view/forgot_otp_page.dart';
import 'package:travel_app/features/auth/view/widgets/auth_text_field.dart';
import 'package:travel_app/features/auth/view/widgets/google_sign_in_button.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => LoginBloc(context.read<AuthRepository>()),
    child: const LoginView(),
  );
}

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<LoginBloc, LoginState>(
        listenWhen: (a, b) => a.status != b.status,
        listener: (context, state) {
          if (state.status == LoginStatus.success) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.home,
              (_) => false,
            );
          } else if (state.formError != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.formError!)));
          }
        },
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppDimens.pagePadding,
                    vertical: AppDimens.minVerticalPadding,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Header(),
                      SizedBox(height: AppDimens.sectionGap),
                      _Form(),
                      SizedBox(height: AppDimens.sectionGap),
                      _Footer(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SvgPicture.asset(
        AppAssets.logo,
        width: AppDimens.logoSize,
        height: AppDimens.logoSize,
      ),
      const SizedBox(height: AppDimens.logoGap),
      Text(
        'Welcome Back',
        textAlign: TextAlign.center,
        style: AppTextStyles.title,
      ),
      const SizedBox(height: AppDimens.titleGap),
      Text(
        'Please enter your details to login',
        textAlign: TextAlign.center,
        style: AppTextStyles.subtitle,
      ),
    ],
  );
}

class _Form extends StatelessWidget {
  const _Form();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LoginBloc>();
    final gap = SizedBox(height: AppDimens.fieldGap);

    return BlocBuilder<LoginBloc, LoginState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
            label: 'Email',
            hint: 'Enter your email',
            errorText: state.emailError,
            validator: AuthValidators.email,
            keyboardType: TextInputType.emailAddress,
            onChanged: (v) => bloc.add(EmailChanged(v)),
          ),
          AuthTextField(
            label: 'Password',
            hint: 'Enter your password',
            errorText: state.passwordError,
            validator: AuthValidators.password,
            obscureText: state.obscure,
            onChanged: (v) => bloc.add(PasswordChanged(v)),
            suffixIcon: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              style: IconButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: SvgPicture.asset(
                state.obscure ? AppAssets.eyeOff : AppAssets.eye,
                width: AppDimens.eyeIconSize,
                height: AppDimens.eyeIconSize,
              ),
              onPressed: () => bloc.add(PasswordVisibilityToggled()),
            ),
          ),
          SizedBox(
            height: AppDimens.rowHeight,
            child: Row(
              children: [
                SizedBox.square(
                  dimension: AppDimens.checkboxSize,
                  child: Checkbox(
                    value: state.remember,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    onChanged: (_) => bloc.add(RememberMeToggled()),
                  ),
                ),
                SizedBox(width: 8),
                GestureDetector(
                  onTap: () => bloc.add(RememberMeToggled()),
                  child: Text('Remember me', style: AppTextStyles.input),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => _openForgotPassword(context, state.email),
                  child: Text('Forgot password ?', style: AppTextStyles.input),
                ),
              ],
            ),
          ),
          gap,
          FilledButton(
            onPressed: state.canSubmit
                ? () => bloc.add(LoginSubmitted())
                : null,
            child: Text(
              state.status == LoginStatus.loading ? 'Logging in...' : 'Login',
            ),
          ),
          gap,
          const GoogleSignInButton(),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppDimens.footerHeight,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Didn't have an account? ", style: AppTextStyles.input),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, '/signup'),
          child: Text(
            'Sign Up',
            style: AppTextStyles.input.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

Future<void> _openForgotPassword(BuildContext context, String email) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final repo = context.read<AuthRepository>();
  final trimmed = email.trim();

  if (AuthValidators.email(trimmed) != null) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Enter your registered email first.')),
      );
    return;
  }

  try {
    await repo.sendResetOtp(trimmed);
    navigator.push(
      MaterialPageRoute(builder: (_) => ForgotOtpPage(email: trimmed)),
    );
  } on ApiException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Something went wrong. Try again.')),
    );
  }
}
