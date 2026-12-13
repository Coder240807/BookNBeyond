import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:travel_app/app/app_routes.dart';
import 'package:travel_app/core/theme/app_assets.dart';
import 'package:travel_app/core/theme/app_decoration.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';
import 'package:travel_app/core/widgets/back_button.dart';
import 'package:travel_app/features/auth/bloc/reset_password/reset_password_bloc.dart';
import 'package:travel_app/features/auth/data/auth_repository.dart';
import 'package:travel_app/features/auth/validators/validators.dart';
import 'package:travel_app/features/auth/view/home_page.dart';

import 'widgets/auth_text_field.dart';

class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({
    super.key,
    required this.email,
    required this.resetToken,
  });

  final String email;
  final String resetToken;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => ResetPasswordBloc(
      resetToken: resetToken,
      repo: context.read<AuthRepository>(),
    ),
    child: ResetPasswordView(email: email),
  );
}

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key, required this.email});

  final String email;

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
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
    final bloc = context.read<ResetPasswordBloc>();

    return Scaffold(
      body: BlocConsumer<ResetPasswordBloc, ResetPasswordState>(
        listenWhen: (a, b) =>
            a.success != b.success || a.formError != b.formError,
        listener: (context, state) {
          if (state.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Password updated. Please log in.')),
            );
            Navigator.of(context)
                .pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
            return;
          }
          final message = state.formError;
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
                    const SizedBox(height: AppDimens.logoGap),
                    Text(
                      'Create New Password',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: AppDimens.signUpFormGap),
                    _ReadOnlyEmail(email: widget.email),
                    const SizedBox(height: AppDimens.fieldGap),
                    AuthTextField(
                      label: 'Create password',
                      hint: 'Enter your password',
                      textInputAction: TextInputAction.next,
                      obscureText: _hidePassword,
                      showError: false,
                      onChanged: (v) => bloc.add(ResetPasswordChanged(v)),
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
                      onChanged: (v) => bloc.add(ResetConfirmChanged(v)),
                      suffixIcon: _eye(
                        _hideConfirm,
                        () => setState(() => _hideConfirm = !_hideConfirm),
                      ),
                    ),
                    FilledButton(
                      onPressed: state.canSubmit
                          ? () => bloc.add(const ResetPasswordSubmitted())
                          : null,
                      child: Text(
                        state.loading ? 'Creating...' : 'Create Password',
                      ),
                    ),
                  ],
                ),
              ),
            ),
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

class _ReadOnlyEmail extends StatelessWidget {
  const _ReadOnlyEmail({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: AppDimens.fieldHeight),
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimens.fieldPadding,
      vertical: AppDimens.fieldVerticalPadding,
    ),
    decoration: AppDecorations.field(),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Email', style: AppTextStyles.label),
        const SizedBox(height: AppDimens.fieldLabelGap),
        Text(
          email,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.input,
        ),
      ],
    ),
  );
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
