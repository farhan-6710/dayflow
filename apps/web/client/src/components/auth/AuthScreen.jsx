import { useState } from "react";
import { Link, Navigate, useSearchParams } from "react-router";

import AuthLayout from "@/components/auth/AuthLayout";
import CheckInbox from "@/components/auth/CheckInbox";
import ForgotPasswordForm from "@/components/auth/ForgotPasswordForm";
import LoginForm from "@/components/auth/LoginForm";
import ResetPasswordForm from "@/components/auth/ResetPasswordForm";
import SignupForm from "@/components/auth/SignupForm";
import { AUTH_FORM_TYPE_PARAM, AUTH_FORM_TYPES } from "@/constants/auth/auth";
import { useAuth } from "@/hooks/auth/useAuth";
import { buildAuthUrl } from "@/utils/auth/authUrlParams";

const { login, signup, forgotPassword, resetPassword } = AUTH_FORM_TYPES;

// The title and the line under it, for each form
const getHeading = (form, config) =>
  ({
    [login]: { title: "Sign in", description: config.signInDescription },
    [signup]: { title: "Create your account", description: config.signUpDescription },
    [forgotPassword]: { title: "Reset your password", description: "We'll email you a link to choose a new one." },
    [resetPassword]: { title: "Choose a new password", description: config.resetDescription },
  })[form];

/** Sign in, sign up, forgot and reset password, switched by the `form-type` query param. */
export default function AuthScreen({ config }) {
  const { user, isPasswordRecovery } = useAuth();
  const [searchParams] = useSearchParams();
  // Set after sign-up: the address that got the confirmation link
  const [inboxEmail, setInboxEmail] = useState(null);

  // Whether a reset link opened this page. It stays true after saving, until the app opens
  const [cameFromResetLink] = useState(isPasswordRecovery);

  // The form on screen. A reset link always opens the reset form, and an unknown type opens sign in
  const requestedForm = isPasswordRecovery ? resetPassword : searchParams.get(AUTH_FORM_TYPE_PARAM);
  const knownForm = Object.values(AUTH_FORM_TYPES).includes(requestedForm) ? requestedForm : login;

  // Someone who signed in the normal way needs a reset link first
  const needsResetLink = knownForm === resetPassword && !cameFromResetLink;
  const form = needsResetLink ? forgotPassword : knownForm;

  // The route guard has already waited for the session, so no user here means the link didn't work
  if (knownForm === resetPassword && !user) {
    return <Navigate to={buildAuthUrl(config.authPath, forgotPassword)} state={{ linkExpired: true }} replace />;
  }

  // Under the form: the way from sign in to sign up, and back
  const switchTo = {
    [login]: { question: "New here?", label: "Create an account", form: signup },
    [signup]: { question: "Already have an account?", label: "Sign in", form: login },
  }[form];
  const switchLink = switchTo && (
    <p className="mt-6 text-center text-sm text-muted-foreground">
      {switchTo.question}{" "}
      <Link to={buildAuthUrl(config.authPath, switchTo.form)} className="text-brand-text underline underline-offset-4">
        {switchTo.label}
      </Link>
    </p>
  );

  // After sign-up: where the confirmation link went, in place of the form
  if (form === signup && inboxEmail) {
    return (
      <AuthLayout config={config}>
        <CheckInbox email={inboxEmail} onChangeEmail={() => setInboxEmail(null)} />
        {switchLink}
      </AuthLayout>
    );
  }

  const { title, description } = getHeading(form, config);

  return (
    <AuthLayout config={config}>
      <header className="mb-6">
        <h1 className="text-3xl leading-tight text-balance sm:text-4xl">{title}</h1>
        <p className="mt-2 text-muted-foreground text-pretty">{description}</p>
      </header>

      {form === login && <LoginForm authPath={config.authPath} homePath={config.homePath} demoDescription={config.demoDescription} />}
      {form === signup && <SignupForm homePath={config.homePath} onConfirmationSent={setInboxEmail} />}
      {form === forgotPassword && <ForgotPasswordForm authPath={config.authPath} homePath={config.homePath} />}
      {form === resetPassword && <ResetPasswordForm homePath={config.homePath} />}

      {switchLink}
    </AuthLayout>
  );
}
