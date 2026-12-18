import EmailCard from "@/components/settings/EmailCard";
import NotificationsPreferencesCard from "@/components/settings/NotificationsPreferencesCard";
import PasswordCard from "@/components/settings/PasswordCard";
import ThemeCard from "@/components/settings/ThemeCard";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import { useEmailChangeCallback } from "@/hooks/settings/useEmailChangeCallback";
import { useUserSettings } from "@/hooks/settings/useUserSettings";

type SettingsViewProps = {
  /** This portal's settings route; the email-change link returns here. */
  settingsPath: string;
  /** This portal's auth route; the password-reset link returns here. */
  authPath: string;
};

export default function SettingsView({ settingsPath, authPath }: SettingsViewProps) {
  useEmailChangeCallback();
  const { isError, refetch } = useUserSettings();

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
              message="Couldn't load your saved settings. Showing the defaults."
              onRetry={() => void refetch()}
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
