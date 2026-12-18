import { useEffect } from "react";
import { Link, Navigate, useSearchParams } from "react-router";

import AuthShellLayout from "@/components/auth/AuthShellLayout";
import DemoAccountDialog from "@/components/auth/DemoAccountDialog";
import ForgotPasswordForm from "@/components/auth/ForgotPasswordForm";
import LoginForm from "@/components/auth/LoginForm";
import ResetPasswordForm from "@/components/auth/ResetPasswordForm";
import SignupForm from "@/components/auth/SignupForm";
import { AUTH_FORM_TYPE_PARAM, AUTH_FORM_TYPES } from "@/constants/auth/auth";
import { useAuth } from "@/hooks/auth/useAuth";
import type { AuthPortalConfig } from "@/types/auth/authPortalConfig";
import { buildAuthUrl } from "@/utils/auth/authUrlParams";

type AuthScreenProps = {
  config: AuthPortalConfig;
};

/** Sign in, sign up, forgot and reset password, switched by the `form-type` query param. */
export default function AuthScreen({ config }: AuthScreenProps) {
  const { user, isPasswordRecovery, clearPasswordRecovery } = useAuth();
  const [searchParams] = useSearchParams();
  const formType = searchParams.get(AUTH_FORM_TYPE_PARAM);

  const isReset = isPasswordRecovery || formType === AUTH_FORM_TYPES.resetPassword;
  const isForgot = formType === AUTH_FORM_TYPES.forgotPassword;
  const isSignup = formType === AUTH_FORM_TYPES.signup;
  // The route guard has already waited for the session, so no user here means the link didn't work.
  const resetLinkInvalid = isReset && !user;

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

  const [title, description] = isReset
    ? ["Choose a new password", config.resetDescription]
    : isForgot
      ? ["Reset your password", "We'll email you a link to choose a new one."]
      : isSignup
        ? ["Create your account", config.signUpDescription]
        : ["Sign in", config.signInDescription];

  return (
    <AuthShellLayout config={config}>
      {config.showDemoLogin && !isReset && !isForgot && !isSignup && <DemoAccountDialog />}
      <header className="mb-6">
        <h1 className="text-3xl leading-tight text-balance sm:text-4xl">{title}</h1>
        <p className="mt-2 text-muted-foreground text-pretty">{description}</p>
      </header>

      {isReset ? (
        <ResetPasswordForm homePath={config.homePath} />
      ) : isForgot ? (
        <ForgotPasswordForm authPath={config.authPath} />
      ) : isSignup ? (
        <SignupForm homePath={config.homePath} />
      ) : (
        <LoginForm authPath={config.authPath} homePath={config.homePath} showDemoLogin={config.showDemoLogin} />
      )}

      {!isReset && !isForgot && (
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
