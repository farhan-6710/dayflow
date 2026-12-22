import { useEffect } from "react";
import { useSearchParams } from "react-router";

import EmailCard from "@/components/settings/EmailCard";
import NotificationsPreferencesCard from "@/components/settings/NotificationsPreferencesCard";
import PasswordCard from "@/components/settings/PasswordCard";
import ThemeCard from "@/components/settings/ThemeCard";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import { useAuth } from "@/hooks/auth/useAuth";
import { useUserSettings } from "@/hooks/settings/useUserSettings";
import { showToast } from "@/utils/shared/showToast";

// What a Supabase email-change link adds to the address
const CALLBACK_PARAMS = ["email-change", "code", "type"];

// settingsPath: this portal's settings route; the email-change link returns here.
// authPath: this portal's auth route; the password-reset link returns here.
export default function SettingsView({ settingsPath, authPath }) {
  const { isError, refetch } = useUserSettings();
  const { refreshUser } = useAuth();
  const [searchParams, setSearchParams] = useSearchParams();
  const hasCallback = CALLBACK_PARAMS.some((param) => searchParams.has(param));

  // Say how it went after opening a link to change the email
  useEffect(() => {
    if (!hasCallback) {
      return;
    }

    let cancelled = false;
    refreshUser().then((user) => {
      if (cancelled) {
        return;
      }
      setSearchParams(
        (current) => {
          CALLBACK_PARAMS.forEach((param) => current.delete(param));
          return current;
        },
        { replace: true },
      );
      if (!user) {
        showToast("error", "Couldn't verify the email change. Try signing in again.");
      } else if (user.new_email) {
        showToast("success", `Almost done: also confirm the link sent to ${user.email}.`);
      } else {
        showToast("success", `Your email is now ${user.email}.`);
      }
    });

    return () => {
      cancelled = true;
    };
  }, [hasCallback, refreshUser, setSearchParams]);

  return (
    <>
      <PageHeader
        heading="Settings"
        description="Manage your account settings and preferences."
      />
      <div className="grid min-w-0 items-start gap-4 lg:grid-cols-2">
        {isError && (
          <div className="lg:col-span-2">
            <ErrorBanner
              message="Couldn't load your saved settings."
              onRetry={() => refetch()}
            />
          </div>
        )}
        <div className="grid min-w-0 gap-4">
          <NotificationsPreferencesCard />
          <ThemeCard />
        </div>
        <div className="grid min-w-0 gap-4">
          <EmailCard settingsPath={settingsPath} />
          <PasswordCard authPath={authPath} />
        </div>
      </div>
    </>
  );
}
