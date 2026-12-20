import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/auth/auth_hero.dart';
import 'package:dayflow/features/auth/auth_step_view.dart';
import 'package:dayflow/services/portal_store.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/banner_art.dart';
import 'package:dayflow/widgets/tab_reveal.dart';
import 'package:dayflow/widgets/pill_switch.dart';

/// The first screen when signed out: sign in to the workspace or the client
/// portal, create an account, and then what to do with the email.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  static const double _formWidth = 440;

  // Stays when going from one form to the other
  final _email = TextEditingController();
  AuthStep _step = AuthStep.signIn;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _open(AuthStep step) => setState(() => _step = step);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == AuthStep.signIn,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _open(AuthStep.signIn);
      },
      child: Scaffold(
        body: ValueListenableBuilder(
          valueListenable: portal,
          builder: (context, side, _) => Column(
            children: [
              // Keeps the form out of the status bar while it scrolls
              Container(
                height: MediaQuery.paddingOf(context).top,
                color: context.palette.card,
                child: const BannerArt(),
              ),
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      AuthHero(portal: side),
                      SafeArea(
                        top: false,
                        child: Center(
                          child: Container(
                            constraints: const BoxConstraints(
                              maxWidth: _formWidth,
                            ),
                            padding: const EdgeInsets.all(AppSpace.xl),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: AppSpace.xl,
                              children: [
                                if (_step != AuthStep.inbox)
                                  PillSwitch(
                                    options: [
                                      for (final portal in AppPortal.values)
                                        (portal, portal.label),
                                    ],
                                    selected: side,
                                    onSelect: portal.choose,
                                  ),
                                TabReveal(
                                  tab: (_step, side),
                                  child: AuthStepView(
                                    step: _step,
                                    isClient: side == AppPortal.client,
                                    email: _email,
                                    onOpen: _open,
                                  ),
                                ),
                              ],
                            ),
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
      ),
    );
  }
}
