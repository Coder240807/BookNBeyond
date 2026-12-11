import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:travel_app/core/theme/app_assets.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';
import 'package:travel_app/core/widgets/back_button.dart';
import 'package:travel_app/features/auth/bloc/forgot_otp/forgot_otp_bloc.dart';
import 'package:travel_app/features/auth/bloc/forgot_otp/forgot_otp_event.dart';
import 'package:travel_app/features/auth/bloc/forgot_otp/forgot_otp_state.dart';
import 'package:travel_app/features/auth/data/auth_repository.dart';
import 'package:travel_app/features/auth/view/reset_password_page.dart';
import 'package:travel_app/features/auth/view/widgets/otp_input.dart';

class ForgotOtpPage extends StatelessWidget {
  const ForgotOtpPage({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ForgotOtpBloc(
        email: email,
        repository: context.read<AuthRepository>(),
      ),
      child: const _ForgotOtpView(),
    );
  }
}

class _ForgotOtpView extends StatelessWidget {
  const _ForgotOtpView();

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ForgotOtpBloc, ForgotOtpState>(
          listenWhen: (p, c) =>
              p.status != c.status && c.status == ForgotOtpStatus.success,
          listener: (context, state) {
            final token = state.resetToken;
            if (token == null) return;
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => ResetPasswordPage(
                  email: context.read<ForgotOtpBloc>().email,
                  resetToken: token,
                ),
              ),
            );
          },
        ),
        BlocListener<ForgotOtpBloc, ForgotOtpState>(
          listenWhen: (p, c) => p.resendCount != c.resendCount,
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(content: Text('OTP sent')));
          },
        ),
      ],
      child: Scaffold(
        body: Stack(
          children: [
            // Centred on the full screen, not just below the header.
            Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimens.pagePadding,
                  // Same top and bottom padding keeps the true centre, and stops
                  // tall content from running under the back button.
                  vertical:
                      MediaQuery.viewPaddingOf(context).top +
                      AppDimens.backButtonSize +
                      AppDimens.backButtonTop,
                ),
                child: const _Content(),
              ),
            ),
            // Pinned below the status bar.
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

class _Content extends StatelessWidget {
  const _Content();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ForgotOtpBloc>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          AppAssets.logo,
          width: AppDimens.logoSize,
          height: AppDimens.logoSize,
        ),
        const SizedBox(height: AppDimens.logoGap),
        Text(
          'Forgot Password',
          textAlign: TextAlign.center,
          style: AppTextStyles.verifyTitle,
        ),
        const SizedBox(height: AppDimens.titleGap),
        Text(
          'Enter the otp received on your registered email.',
          textAlign: TextAlign.center,
          style: AppTextStyles.verifySubtitle,
        ),
        const SizedBox(height: AppDimens.otpSubtitleGap),

        BlocBuilder<ForgotOtpBloc, ForgotOtpState>(
          buildWhen: (p, c) =>
              p.hasError != c.hasError ||
              p.errorMessage != c.errorMessage ||
              p.resendCount != c.resendCount,
          builder: (context, state) => Column(
            children: [
              OtpFields(
                key: ValueKey(state.resendCount),
                hasError: state.hasError,
                onChanged: (v) => bloc.add(ForgotOtpChanged(v)),
              ),
              if (state.errorMessage != null) ...[
                const SizedBox(height: AppDimens.errorGap),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(state.errorMessage!, style: AppTextStyles.error),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: AppDimens.otpResendGap),
        GestureDetector(
          onTap: () => bloc.add(const ForgotOtpResendPressed()),
          child: Text('Resend otp', style: AppTextStyles.resend),
        ),
        const SizedBox(height: AppDimens.otpButtonGap),

        BlocBuilder<ForgotOtpBloc, ForgotOtpState>(
          buildWhen: (p, c) =>
              p.isComplete != c.isComplete || p.isSubmitting != c.isSubmitting,
          builder: (context, state) => SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: state.isComplete && !state.isSubmitting
                  ? () => bloc.add(const ForgotOtpSubmitted())
                  : null,
              child: state.isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.onPrimary,
                      ),
                    )
                  : const Text('Continue'),
            ),
          ),
        ),
      ],
    );
  }
}
