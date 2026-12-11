import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';
import 'package:travel_app/core/widgets/back_button.dart';
import 'package:travel_app/features/auth/validators/validators.dart';

import '../../../core/theme/app_assets.dart';

import '../bloc/signup_bloc.dart';
import '../data/auth_repository.dart';
import 'widgets/auth_text_field.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => SignUpBloc(context.read<AuthRepository>()),
    child: const SignUpView(),
  );
}

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  // Visual-only state, so it stays out of the bloc.
  bool _hidePassword = true;
  bool _hideConfirm = true;

  Widget _eye(bool hidden, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: SvgPicture.asset(
      hidden ? AppAssets.eyeOff : AppAssets.eye,
      width: AppDimens.eyeIconSize,
      height: AppDimens.eyeIconSize,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SignUpBloc>();
    const buttonGap = SizedBox(height: AppDimens.signUpButtonGap);

    return Scaffold(
      body: BlocConsumer<SignUpBloc, SignUpState>(
        listenWhen: (a, b) =>
            a.success != b.success || a.formError != b.formError,
        listener: (context, state) {
          final message = state.success
              ? 'Check your email for the OTP.'
              : state.formError;
          if (message != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          }
        },
        builder: (context, state) => Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimens.pagePadding,
                  vertical:
                      MediaQuery.viewPaddingOf(context).top +
                      AppDimens.backButtonSize +
                      AppDimens.backButtonTop,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: SvgPicture.asset(
                        AppAssets.logo,
                        width: AppDimens.logoSize,
                        height: AppDimens.logoSize,
                      ),
                    ),
                    const SizedBox(height: AppDimens.signUpHeaderGap),
                    Text(
                      'Create Account',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: AppDimens.titleGap),
                    Text(
                      'Please enter the details to create account',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.signUpSubtitle,
                    ),
                    const SizedBox(height: AppDimens.signUpFormGap),
                    AuthTextField(
                      label: 'Email',
                      hint: 'Enter your email',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: AuthValidators.email,
                      errorText: state.emailError,
                      onChanged: (v) => bloc.add(SignUpEmailChanged(v)),
                    ),
                    AuthTextField(
                      label: 'Create password',
                      hint: 'Enter your password',
                      textInputAction: TextInputAction.next,
                      obscureText: _hidePassword,
                      showError: false, // the checklist covers this
                      onChanged: (v) => bloc.add(SignUpPasswordChanged(v)),
                      suffixIcon: _eye(
                        _hidePassword,
                        () => setState(() => _hidePassword = !_hidePassword),
                      ),
                    ),
                    const SizedBox(height: AppDimens.checklistTopGap),
                    _Rule(
                      'At least ${AuthValidators.minPasswordLength} characters',
                      AuthValidators.hasMinLength(state.password),
                    ),
                    _Rule(
                      'Contain one symbol',
                      AuthValidators.hasSymbol(state.password),
                    ),
                    _Rule(
                      'Contain one capital letter',
                      AuthValidators.hasUppercase(state.password),
                    ),
                    _Rule(
                      'Contain one lowercase letter',
                      AuthValidators.hasLowercase(state.password),
                    ),
                    _Rule(
                      'Contain one number',
                      AuthValidators.hasNumber(state.password),
                    ),
                    const SizedBox(height: AppDimens.checklistBottomGap),
                    AuthTextField(
                      label: 'Confirm password',
                      hint: 'Re-enter your password',
                      obscureText: _hideConfirm,
                      validator: (v) =>
                          AuthValidators.confirmPassword(v, state.password),
                      onChanged: (v) => bloc.add(SignUpConfirmChanged(v)),
                      suffixIcon: _eye(
                        _hideConfirm,
                        () => setState(() => _hideConfirm = !_hideConfirm),
                      ),
                    ),
                    FilledButton(
                      onPressed: state.canSubmit
                          ? () => bloc.add(SignUpSubmitted())
                          : null,
                      child: Text(state.loading ? 'Signing up...' : 'Sign Up'),
                    ),
                    buttonGap,
                    OutlinedButton(
                      onPressed: () {}, // TODO: Google sign-in
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            AppAssets.google,
                            width: AppDimens.googleIconSize,
                            height: AppDimens.googleIconSize,
                          ),
                          const SizedBox(width: AppDimens.buttonIconGap),
                          const Text('Continue with Google'),
                        ],
                      ),
                    ),
                    buttonGap,
                    SizedBox(
                      height: AppDimens.signUpFooterHeight,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: AppTextStyles.input,
                          ),
                          GestureDetector(
                            onTap: () => Navigator.maybePop(context),
                            child: Text(
                              'Login',
                              style: AppTextStyles.input.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Pinned to the top, below the status bar.
            const SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: AppDimens.pagePadding,
                  top: AppDimens.backButtonTop,
                ),
                child: AppBackButton(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule(this.text, this.met);
  final String text;
  final bool met;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppDimens.checkRowHeight,
    child: Row(
      children: [
        SvgPicture.asset(
          met ? AppAssets.fulfilled : AppAssets.notFulfilled,
          width: 14,
          height: 14,
        ),
        const SizedBox(width: 6),
        Text(text, style: AppTextStyles.label),
      ],
    ),
  );
}
