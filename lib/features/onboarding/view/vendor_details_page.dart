import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:travel_app/core/theme/app_assets.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';
import 'package:travel_app/core/widgets/back_button.dart';
import 'package:travel_app/features/auth/validators/validators.dart';
import 'package:travel_app/features/auth/view/widgets/auth_text_field.dart';
import 'package:travel_app/features/onboarding/cubit/vendor/vendor_details.dart';
import 'package:travel_app/features/onboarding/view/widgets/select_field.dart';

class VendorDetailsPage extends StatelessWidget {
  const VendorDetailsPage({
    super.key,
    required this.title,
    required this.primaryLabel,
    required this.primaryHint,
    required this.primaryValidator,
    required this.onContinue,
    this.options,
  });

  final String title;
  final String primaryLabel;
  final String primaryHint;
  final String? Function(String?) primaryValidator;
  final void Function(BuildContext context, VendorDetails details) onContinue;

  final List<String>? options;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => VendorDetailsCubit(primaryValidator),
    child: _View(this),
  );
}

class _View extends StatelessWidget {
  const _View(this.page);

  final VendorDetailsPage page;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VendorDetailsCubit>();

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<VendorDetailsCubit, VendorDetailsState>(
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
                Text(
                  page.title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title,
                ),
                const SizedBox(height: AppDimens.roleSectionGap),
                if (page.options != null)
                  SelectField(
                    label: page.primaryLabel,
                    options: page.options!,
                    value: state.primary.isEmpty ? null : state.primary,
                    isRequired: true,
                    onChanged: cubit.primaryChanged,
                  )
                else
                  AuthTextField(
                    label: page.primaryLabel,
                    hint: page.primaryHint,
                    isRequired: true,
                    bottomGap: AppDimens.setupFieldGap,
                    textInputAction: TextInputAction.next,
                    validator: page.primaryValidator,
                    onChanged: cubit.primaryChanged,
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
                  label: 'Operating City',
                  hint: 'Enter your operating city',
                  showError: false,
                  textInputAction: TextInputAction.done,
                  onChanged: cubit.cityChanged,
                ),
                const SizedBox(height: AppDimens.roleSectionGap),
                FilledButton(
                  onPressed: state.canSubmit
                      ? () => page.onContinue(context, state.details)
                      : null,
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
