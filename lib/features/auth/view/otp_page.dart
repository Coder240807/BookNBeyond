import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:travel_app/core/theme/app_assets.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';
import 'package:travel_app/core/widgets/back_button.dart';
import 'package:travel_app/features/auth/bloc/otp/otp_bloc.dart';
import 'package:travel_app/features/auth/bloc/otp/otp_event.dart';
import 'package:travel_app/features/auth/bloc/otp/otp_state.dart';
import 'package:travel_app/features/auth/data/auth_repository.dart';
import 'package:travel_app/features/auth/view/home_page.dart';

import 'widgets/otp_input.dart';

class OtpPage extends StatelessWidget {
  const OtpPage({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          OtpBloc(email: email, repository: context.read<AuthRepository>()),
      child: const _OtpView(),
    );
  }
}

class _OtpView extends StatelessWidget {
  const _OtpView();

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<OtpBloc, OtpState>(
          listenWhen: (p, c) =>
              p.status != c.status && c.status == OtpStatus.success,
          listener: (context, state) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const HomePage()),
              (_) => false,
            );
          },
        ),
        BlocListener<OtpBloc, OtpState>(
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
            Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimens.pagePadding,
                  vertical:
                      MediaQuery.viewPaddingOf(context).top +
                      AppDimens.backButtonSize +
                      AppDimens.backButtonTop,
                ),
                child: const _Content(),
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

class _Content extends StatelessWidget {
  const _Content();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<OtpBloc>();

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
          'Verify Account',
          textAlign: TextAlign.center,
          style: AppTextStyles.verifyTitle,
        ),
        const SizedBox(height: AppDimens.titleGap),
        Text(
          'Enter the otp received on your entered email.',
          textAlign: TextAlign.center,
          style: AppTextStyles.verifySubtitle,
        ),
        const SizedBox(height: AppDimens.otpSubtitleGap),

        BlocBuilder<OtpBloc, OtpState>(
          buildWhen: (p, c) =>
              p.hasError != c.hasError ||
              p.errorMessage != c.errorMessage ||
              p.resendCount != c.resendCount,
          builder: (context, state) => Column(
            children: [
              OtpFields(
                key: ValueKey(state.resendCount),
                hasError: state.hasError,
                onChanged: (v) => bloc.add(OtpChanged(v)),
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
          onTap: () => bloc.add(const OtpResendPressed()),
          child: Text('Resend otp', style: AppTextStyles.resend),
        ),
        const SizedBox(height: AppDimens.otpButtonGap),

        BlocBuilder<OtpBloc, OtpState>(
          buildWhen: (p, c) =>
              p.isComplete != c.isComplete || p.isSubmitting != c.isSubmitting,
          builder: (context, state) => SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: state.isComplete && !state.isSubmitting
                  ? () => bloc.add(const OtpSubmitted())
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
                  : const Text('Verify'),
            ),
          ),
        ),
      ],
    );
  }
}
