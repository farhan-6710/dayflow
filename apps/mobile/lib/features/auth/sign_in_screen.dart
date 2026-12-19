import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/auth/auth_brand_header.dart';
import 'package:dayflow/features/auth/demo_account_card.dart';
import 'package:dayflow/features/auth/sign_in_form.dart';
import 'package:dayflow/theme/app_colors.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// The first screen when signed out. The demo card can be dismissed.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _showDemo = true;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: Column(
          children: [
            // The charcoal stays behind the status bar while the form scrolls
            Container(
              height: MediaQuery.paddingOf(context).top,
              color: AppColors.banner,
            ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    const AuthBrandHeader(),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: EdgeInsets.all(PageScaffold.sideOf(context)),
                        child: Column(
                          children: [
                            AnimatedSize(
                              duration: const Duration(milliseconds: 180),
                              child: _showDemo
                                  ? Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppSpace.lg,
                                      ),
                                      child: DemoAccountCard(
                                        onDismiss: () =>
                                            setState(() => _showDemo = false),
                                      ),
                                    )
                                  : const SizedBox(width: double.infinity),
                            ),
                            const SignInForm(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
