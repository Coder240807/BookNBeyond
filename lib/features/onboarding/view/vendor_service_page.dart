import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:travel_app/app/app_routes.dart';

import 'package:travel_app/core/theme/app_assets.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';
import 'package:travel_app/core/widgets/back_button.dart';
import 'package:travel_app/features/onboarding/cubit/vendor/vendor.dart';
import 'package:travel_app/features/onboarding/view/widgets/vendor_card.dart';

class VendorServicePage extends StatelessWidget {
  const VendorServicePage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => VendorServiceCubit(), child: const _View());
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    const sidePadding = EdgeInsets.symmetric(horizontal: AppDimens.pagePadding);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: AppDimens.pagePadding),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AppBackButton(),
                ),
              ),
              const SizedBox(height: AppDimens.vendorBackGap),
              const Padding(padding: sidePadding, child: _Header()),
              const SizedBox(height: AppDimens.vendorSectionGap),
              VendorCardCarousel(
                onChanged: (item) =>
                    context.read<VendorServiceCubit>().select(item.type),
              ),
              const SizedBox(height: AppDimens.vendorButtonGap),
              const _ContinueButton(),
            ],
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
      const SizedBox(height: AppDimens.vendorHeaderGap),
      Text(
        'Setup your account as\nVendor',
        textAlign: TextAlign.center,
        style: AppTextStyles.title,
      ),
      const SizedBox(height: AppDimens.vendorHeaderGap),
      Text(
        'Select your preferred service from below',
        textAlign: TextAlign.center,
        style: AppTextStyles.subtitleRegular,
      ),
    ],
  );
}

class _ContinueButton extends StatelessWidget {
  const _ContinueButton();

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: AppDimens.vendorButtonWidth,
      height: AppDimens.buttonHeight,
      child: Material(
        color: AppColors.primary,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            final type = context.read<VendorServiceCubit>().state;
            Navigator.pushNamed(
              context,
              type == VendorCardType.transportation
                  ? AppRoutes.vendorTransportation
                  : AppRoutes.vendorAccommodation,
            );
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                left: AppDimens.vendorArrowLeft,
                top: AppDimens.vendorArrowTop,
                child: Container(
                  width: AppDimens.vendorArrowSize,
                  height: AppDimens.vendorArrowSize,
                  decoration: const BoxDecoration(
                    color: AppColors.card,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: SvgPicture.asset(
                    AppAssets.arrowUpRight,
                    width: AppDimens.vendorArrowIconSize,
                    height: AppDimens.vendorArrowIconSize,
                  ),
                ),
              ),
              Text(
                'Continue',
                style: AppTextStyles.button.copyWith(
                  color: AppColors.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
