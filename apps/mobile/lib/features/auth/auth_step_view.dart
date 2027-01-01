import 'package:dayflow/features/auth/check_inbox.dart';
import 'package:dayflow/features/auth/sign_in_form.dart';
import 'package:dayflow/features/auth/sign_up_form.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/title_and_note.dart';
import 'package:material_ui/material_ui.dart';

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
        _AuthHeading(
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
        _AuthHeading(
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

/// The title above a form of the sign-in screen, and a line under it.
class _AuthHeading extends StatelessWidget {
  const _AuthHeading({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: TitleAndNote(
        title: title,
        titleStyle: AppTextStyles.bannerTitle,
        titleLines: null,
        note: text,
        noteStyle: AppTextStyles.body,
        noteLines: null,
        spacing: AppSpace.xs,
      ),
    );
  }
}
