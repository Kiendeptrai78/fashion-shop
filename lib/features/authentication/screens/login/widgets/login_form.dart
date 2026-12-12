import 'package:fashion_business_app/common/widgets/login_signup/form_divider.dart';
import 'package:fashion_business_app/utils/constants/image_strings.dart';
import 'package:fashion_business_app/utils/localization/shop_locale.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:fashion_business_app/features/authentication/controllers/login/login_controller.dart';
import 'package:fashion_business_app/features/authentication/screens/password/forget_password.dart';
import 'package:fashion_business_app/features/authentication/screens/signup/signup.dart';
import 'package:fashion_business_app/utils/constants/sizes.dart';
import 'package:fashion_business_app/utils/constants/text_strings.dart';
import 'package:fashion_business_app/utils/validators/validation.dart';

class TLoginForm extends StatelessWidget {
  const TLoginForm({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<LoginController>() ? Get.find<LoginController>() : Get.put(LoginController());
    return Form(
        key: controller.loginFormKey,
        child: Padding(
          padding:
              EdgeInsets.zero,
          child: Column(
            children: [
              ///email
              TextFormField(
                controller: controller.email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.username, AutofillHints.email],
                textInputAction: TextInputAction.next,
                autocorrect: false,
                validator: (value) => TValidator.validateEmail(value) ,
                decoration: InputDecoration(
                    prefixIcon: const Icon(Iconsax.direct_right),
                    labelText: TTexts.email.tr, hintText: 'you@example.com'),
              ),
              const SizedBox(
                height: TSizes.spaceBtwInoutFields,
              ),

              ///password
              Obx(() => TextFormField(
                controller: controller.password,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                autocorrect: false,
                enableSuggestions: false,
                validator: (value) => TValidator.validatePassword(value),
                obscureText: controller.hidePassword.value,
                expands: false,
                decoration:  InputDecoration(
                    labelText: TTexts.password.tr,
                    prefixIcon: const Icon(Iconsax.password_check),
                    suffixIcon: IconButton(
                        onPressed: () => controller.hidePassword.value = !controller.hidePassword.value,
                        icon:  Icon(controller.hidePassword.value ? Iconsax.eye_slash : Iconsax.eye)
                    )
                ),
              )),
              const SizedBox(
                height: TSizes.spaceBtwInoutFields / 2,
              ),

              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Obx(() => Checkbox(
                                value: controller.rememberMe.value,
                                visualDensity: VisualDensity.compact,
                                onChanged: (value) =>
                                    controller.rememberMe.value = value ?? false,
                              )),
                        ),
                        const SizedBox(width: 8),
                        const Flexible(
                          child: ShopText(
                            TTexts.rememberMe,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () => Get.to(() => const ForgetPassword()),
                      style: TextButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const ShopText(
                        TTexts.forgetPassword,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: TSizes.spaceBtwSections,
              ),

              ///Sign in button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                    onPressed: () => controller.emailAndPasswordSignIn(),
                    child: const ShopText(TTexts.signIn)),
              ),
              const SizedBox(
                height: TSizes.spaceBtwItems,
              ),

              const TFormDivider(dividerText: TTexts.orSignInWith),
              const SizedBox(height: TSizes.spaceBtwItems),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => controller.googleSignIn(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image(
                        width: 20,
                        height: 20,
                        image: AssetImage(TImages.google),
                      ),
                      SizedBox(width: 10),
                      Flexible(
                        child: ShopText(
                          'Continue with Google',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center, children: [
                  const ShopText('New to VELORA?'),
                  TextButton(onPressed: () => Get.to(() => const SignupScreen()),
                    child: const ShopText(TTexts.createAccount)),
                ]),
            ],
          ),
        ));
  }
}
