import { useEffect, useState } from "react";
import { Link, Navigate, useSearchParams } from "react-router";

import AuthShellLayout from "@/components/auth/AuthShellLayout";
import CheckInbox from "@/components/auth/CheckInbox";
import DemoAccountDialog from "@/components/auth/DemoAccountDialog";
import ForgotPasswordForm from "@/components/auth/ForgotPasswordForm";
import LoginForm from "@/components/auth/LoginForm";
import ResetPasswordForm from "@/components/auth/ResetPasswordForm";
import SignupForm from "@/components/auth/SignupForm";
import { AUTH_FORM_TYPE_PARAM, AUTH_FORM_TYPES } from "@/constants/auth/auth";
import { useAuth } from "@/hooks/auth/useAuth";
import { buildAuthUrl } from "@/utils/auth/authUrlParams";

/** Sign in, sign up, forgot and reset password, switched by the `form-type` query param. */
export default function AuthScreen({ config }) {
  const { user, isPasswordRecovery, clearPasswordRecovery } = useAuth();
  const [searchParams] = useSearchParams();
  const formType = searchParams.get(AUTH_FORM_TYPE_PARAM);
  // Set after sign-up: the address that got the confirmation link
  const [inboxEmail, setInboxEmail] = useState(null);

  const isReset = isPasswordRecovery || formType === AUTH_FORM_TYPES.resetPassword;
  const isForgot = !isReset && formType === AUTH_FORM_TYPES.forgotPassword;
  const isSignup = !isReset && formType === AUTH_FORM_TYPES.signup;
  const isLogin = !isReset && !isForgot && !isSignup;
  const isInboxCheck = isSignup && inboxEmail !== null;
  // The route guard has already waited for the session, so no user here means the link didn't work.
  const resetLinkInvalid = isReset && !user;

  // A reset link that did not work ends the reset
  useEffect(() => {
    if (resetLinkInvalid) {
      clearPasswordRecovery();
    }
  }, [resetLinkInvalid, clearPasswordRecovery]);

  if (resetLinkInvalid) {
    return (
      <Navigate
        to={buildAuthUrl(config.authPath, AUTH_FORM_TYPES.forgotPassword)}
        state={{ linkExpired: true }}
        replace
      />
    );
  }

  let title = "Sign in";
  let description = config.signInDescription;
  if (isReset) {
    title = "Choose a new password";
    description = config.resetDescription;
  } else if (isForgot) {
    title = "Reset your password";
    description = "We'll email you a link to choose a new one.";
  } else if (isSignup) {
    title = "Create your account";
    description = config.signUpDescription;
  }

  return (
    <AuthShellLayout config={config}>
      {config.showDemoLogin && isLogin && <DemoAccountDialog />}
      {isInboxCheck && <CheckInbox email={inboxEmail} onChangeEmail={() => setInboxEmail(null)} />}
      {!isInboxCheck && (
        <header className="mb-6">
          <h1 className="text-3xl leading-tight text-balance sm:text-4xl">{title}</h1>
          <p className="mt-2 text-muted-foreground text-pretty">{description}</p>
        </header>
      )}

      {isReset && <ResetPasswordForm homePath={config.homePath} />}
      {isForgot && <ForgotPasswordForm authPath={config.authPath} />}
      {isSignup && !isInboxCheck && <SignupForm homePath={config.homePath} onConfirmationSent={setInboxEmail} />}
      {isLogin && (
        <LoginForm authPath={config.authPath} homePath={config.homePath} showDemoLogin={config.showDemoLogin} />
      )}

      {(isLogin || isSignup) && (
        <p className="mt-6 text-center text-sm text-muted-foreground">
          {isSignup ? "Already have an account?" : "New here?"}{" "}
          <Link
            to={buildAuthUrl(config.authPath, isSignup ? AUTH_FORM_TYPES.login : AUTH_FORM_TYPES.signup)}
            className="text-foreground underline underline-offset-4"
          >
            {isSignup ? "Sign in" : "Create an account"}
          </Link>
        </p>
      )}
    </AuthShellLayout>
  );
}
