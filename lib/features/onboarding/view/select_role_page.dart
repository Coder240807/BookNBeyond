import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:travel_app/app/app_routes.dart';
import 'package:travel_app/core/theme/app_assets.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/core/theme/app_decoration.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';
import 'package:travel_app/core/widgets/back_button.dart';
import 'package:travel_app/features/onboarding/cubit/select_role/select_role.dart';

class SelectRolePage extends StatelessWidget {
  const SelectRolePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SelectRoleCubit(),
    child: const SelectRoleView(),
  );
}

class SelectRoleView extends StatelessWidget {
  const SelectRoleView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SelectRoleCubit>();

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<SelectRoleCubit, AppRole?>(
          builder: (context, role) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.pagePadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Navigator.canPop(context)
                      ? const AppBackButton()
                      : const SizedBox(height: AppDimens.backButtonSize),
                ),
                const SizedBox(height: AppDimens.selectRoleTopGap),
                const _Header(),
                const SizedBox(height: AppDimens.roleSectionGap),
                _RoleCard(
                  title: 'Traveller',
                  description: 'Discover and book your next trip',
                  selected: role == AppRole.traveller,
                  onTap: () => cubit.select(AppRole.traveller),
                ),
                const SizedBox(height: AppDimens.roleCardGap),
                _RoleCard(
                  title: 'Vendor',
                  description: 'List your services and manage your bookings',
                  selected: role == AppRole.vendor,
                  onTap: () => cubit.select(AppRole.vendor),
                ),
                const SizedBox(height: AppDimens.roleSectionGap),
                FilledButton(
                  onPressed: role == null
                      ? null
                      : () => Navigator.pushNamed(
                          context,
                          role == AppRole.traveller
                              ? AppRoutes.travellerSetup
                              : AppRoutes.vendorOnboarding,
                        ),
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
        'Select your Role',
        textAlign: TextAlign.center,
        style: AppTextStyles.title,
      ),
      const SizedBox(height: AppDimens.titleGap),
      Text(
        'Tell us how you’ll use the app.',
        textAlign: TextAlign.center,
        style: AppTextStyles.subtitle,
      ),
    ],
  );
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final String title, description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: AppDimens.roleCardHeight,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.fieldPadding,
        vertical: AppDimens.fieldVerticalPadding,
      ),
      decoration: AppDecorations.roleCard(selected: selected),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.roleTitle),
                const SizedBox(height: AppDimens.titleGap),
                Text(description, style: AppTextStyles.roleDescription),
              ],
            ),
          ),
          _Radio(selected: selected),
        ],
      ),
    ),
  );
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: AppDimens.radioSize,
    height: AppDimens.radioSize,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.primary),
    ),
    child: selected
        ? Container(
            width: AppDimens.radioSize / 2,
            height: AppDimens.radioSize / 2,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
            ),
          )
        : null,
  );
}
