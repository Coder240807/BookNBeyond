import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:travel_app/app/app_routes.dart';

import 'package:travel_app/core/theme/app_assets.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';
import 'package:travel_app/core/widgets/back_button.dart';
import 'package:travel_app/features/auth/validators/validators.dart';
import 'package:travel_app/features/auth/view/widgets/auth_text_field.dart';
import 'package:travel_app/features/onboarding/bloc/traveller/traveller.dart';

import 'package:travel_app/features/onboarding/data/onboarding_repository.dart';

class TravellerSetupPage extends StatelessWidget {
  const TravellerSetupPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        TravellerSetupCubit(context.read<OnboardingRepository>()),
    child: const _View(),
  );
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TravellerSetupCubit>();

    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<TravellerSetupCubit, TravellerSetupState>(
          listenWhen: (a, b) => a.success != b.success || a.error != b.error,
          listener: (context, state) {
            if (state.success) {
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.home,
                (_) => false,
              );
            } else if (state.error != null) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.error!)));
            }
          },
          builder: (context, state) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.pagePadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AppBackButton(),
                ),
                const SizedBox(height: AppDimens.selectRoleTopGap),
                Center(
                  child: SvgPicture.asset(
                    AppAssets.logo,
                    width: AppDimens.logoSize,
                    height: AppDimens.logoSize,
                  ),
                ),
                const SizedBox(height: AppDimens.logoGap),
                // Two lines of 29 = 58
                Text(
                  'Setup your account as\nTraveller',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title,
                ),
                const SizedBox(height: AppDimens.roleSectionGap),
                AuthTextField(
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  isRequired: true,
                  bottomGap: AppDimens.setupFieldGap,
                  textInputAction: TextInputAction.next,
                  validator: AuthValidators.fullName,
                  onChanged: cubit.nameChanged,
                ),
                AuthTextField(
                  label: 'Phone Number',
                  hint: 'Enter your phone number',
                  bottomGap: AppDimens.setupFieldGap,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: AuthValidators.phone,
                  onChanged: cubit.phoneChanged,
                ),
                AuthTextField(
                  label: 'City',
                  hint: 'Enter your city',
                  showError: false,
                  textInputAction: TextInputAction.done,
                  onChanged: cubit.cityChanged,
                ),
                const SizedBox(height: AppDimens.roleSectionGap),
                FilledButton(
                  onPressed: state.canSubmit ? cubit.submit : null,
                  child: Text(state.loading ? 'Please wait...' : 'Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
