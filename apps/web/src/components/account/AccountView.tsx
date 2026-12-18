import AccountProfileSummary from "@/components/account/AccountProfileSummary";
import AccountQuickLinks from "@/components/account/AccountQuickLinks";
import AccountStats from "@/components/account/AccountStats";
import ProfileCard from "@/components/account/ProfileCard";
import PageHeader from "@/components/shared/PageHeader";
import { useAuth } from "@/hooks/auth/useAuth";

type AccountViewProps = {
  settingsPath: string;
  homePath: string;
  tasksPath: string;
  projectsPath: string;
  roleLabel: string;
  /** The workspace numbers. Left out in the client portal */
  showStats: boolean;
};

export default function AccountView({
  settingsPath,
  homePath,
  tasksPath,
  projectsPath,
  roleLabel,
  showStats,
}: AccountViewProps) {
  const { user, profile } = useAuth();

  return (
    <>
      <PageHeader
        heading="Your profile"
        description="A quiet overview of your identity, activity, and shortcuts."
      />
      <div className="grid min-w-0 items-start gap-4 lg:grid-cols-[minmax(0,22rem)_minmax(0,1fr)]">
        <div className="grid min-w-0 gap-4">
          <AccountProfileSummary roleLabel={roleLabel} memberSince={user?.created_at ?? null} />
          {/* The key starts the form again from the saved profile after each save */}
          <ProfileCard key={`${profile?.display_name}|${profile?.avatar_url}`} />
        </div>
        <div className="grid min-w-0 gap-4">
          {showStats && <AccountStats />}
          <AccountQuickLinks
            homePath={homePath}
            tasksPath={tasksPath}
            projectsPath={projectsPath}
            settingsPath={settingsPath}
          />
        </div>
      </div>
    </>
  );
}
