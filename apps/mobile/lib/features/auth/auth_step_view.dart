import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/auth/auth_heading.dart';
import 'package:dayflow/features/auth/check_inbox.dart';
import 'package:dayflow/features/auth/sign_in_form.dart';
import 'package:dayflow/features/auth/sign_up_form.dart';

enum AuthStep { signIn, signUp, inbox }

/// What the sign-in screen shows now: a form with its title, or where the link
/// was sent.
class AuthStepView extends StatelessWidget {
  const AuthStepView({
    super.key,
    required this.step,
    required this.isClient,
    required this.email,
    required this.onOpen,
  });

  final AuthStep step;

  /// For the client portal.
  final bool isClient;
  final TextEditingController email;
  final ValueChanged<AuthStep> onOpen;

  @override
  Widget build(BuildContext context) => switch (step) {
    AuthStep.signIn => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthHeading(
          title: 'Sign in',
          text: isClient
              ? 'Use the email your freelancer has for you.'
              : 'Your tasks, projects and reminders are waiting.',
        ),
        SignInForm(
          email: email,
          onCreateAccount: () => onOpen(AuthStep.signUp),
        ),
      ],
    ),
    AuthStep.signUp => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthHeading(
          title: 'Create your account',
          text: isClient
              ? 'Use the same email your freelancer has for you.'
              : 'Add your name, email and a password to get started.',
        ),
        SignUpForm(
          email: email,
          onMustConfirm: () => onOpen(AuthStep.inbox),
          onSignIn: () => onOpen(AuthStep.signIn),
        ),
      ],
    ),
    AuthStep.inbox => CheckInbox(
      email: email.text.trim(),
      onChangeEmail: () => onOpen(AuthStep.signUp),
      onSignIn: () => onOpen(AuthStep.signIn),
    ),
  };
}
