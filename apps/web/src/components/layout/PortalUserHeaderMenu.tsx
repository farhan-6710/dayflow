import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { ArrowLeftRight, ChevronDown, CircleHelp, LogOut, Settings, UserRound } from "lucide-react";
import { Link, useLocation } from "react-router";
import { AnimatePresence } from "framer-motion";

import LogOutDialog from "@/components/layout/LogOutDialog";
import UserAvatar from "@/components/shared/UserAvatar";
import { SUPPORT_URL } from "@/constants/layout/support";
import { CLIENT_PORTAL_DASHBOARD_PATH, CLIENT_PORTAL_PREFIX } from "@/constants/routes/clientPortalRoutes";
import { WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { useUserDisplay } from "@/hooks/auth/useUserDisplay";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { linkClientPortalUser } from "@/services/client-portal/clientPortalService";

type PortalUserHeaderMenuProps = {
  accountPath: string;
  settingsPath: string;
  signOutRedirect: string;
};

export default function PortalUserHeaderMenu({
  accountPath,
  settingsPath,
  signOutRedirect,
}: PortalUserHeaderMenuProps) {
  const { user } = useAuth();
  const { displayName, firstName, initials, avatarUrl, email } = useUserDisplay();
  const [confirmOpen, setConfirmOpen] = useState(false);

  const isInClientPortal = useLocation().pathname.startsWith(CLIENT_PORTAL_PREFIX);

  // In the workspace, check if this user is also someone's client
  const isClient = useQuery({
    queryKey: QUERY_KEYS.PORTAL_MENU_LINK(user?.id ?? ""),
    queryFn: linkClientPortalUser,
    enabled: Boolean(user) && !isInClientPortal,
    meta: { keepOnNavigate: true },
  });

  return (
    <>
      {/* Non-modal: a modal menu closing while the dialog opens leaves the page unclickable. */}
      <DropdownMenu modal={false}>
        <DropdownMenuTrigger
          aria-label={`Account menu for ${displayName}`}
          className="inline-flex h-10 shrink-0 items-center gap-1.5 rounded-full border border-border bg-card p-1 transition-colors outline-none hover:bg-accent focus-visible:ring-[3px] focus-visible:ring-ring/50 sm:pr-2.5"
        >
          <UserAvatar src={avatarUrl} initials={initials} alt="" className="size-8" />
          <span className="hidden max-w-28 truncate text-sm sm:inline">{firstName}</span>
          <ChevronDown className="hidden size-4 text-muted-foreground sm:block" aria-hidden="true" />
        </DropdownMenuTrigger>
        <DropdownMenuContent align="end" sideOffset={8} className="w-60">
          <DropdownMenuLabel className="grid font-normal">
            <span className="truncate text-sm text-foreground">{displayName}</span>
            <span className="truncate text-xs text-muted-foreground">{email}</span>
          </DropdownMenuLabel>
          <DropdownMenuSeparator />
          <DropdownMenuItem asChild>
            <Link to={accountPath}>
              <UserRound aria-hidden="true" />
              Account
            </Link>
          </DropdownMenuItem>
          <DropdownMenuItem asChild>
            <Link to={settingsPath}>
              <Settings aria-hidden="true" />
              Settings
            </Link>
          </DropdownMenuItem>
          {(isInClientPortal || isClient.data) && (
            <DropdownMenuItem asChild>
              <Link to={isInClientPortal ? WORKSPACE_DASHBOARD_PATH : CLIENT_PORTAL_DASHBOARD_PATH}>
                <ArrowLeftRight aria-hidden="true" />
                {isInClientPortal ? "My workspace" : "Client portal"}
              </Link>
            </DropdownMenuItem>
          )}
          <DropdownMenuItem asChild>
            <a href={SUPPORT_URL} target="_blank" rel="noopener noreferrer">
              <CircleHelp aria-hidden="true" />
              Help & support
            </a>
          </DropdownMenuItem>
          <DropdownMenuSeparator />
          <DropdownMenuItem onSelect={() => setConfirmOpen(true)}>
            <LogOut className="text-destructive" aria-hidden="true" />
            Log Out
          </DropdownMenuItem>
        </DropdownMenuContent>
      </DropdownMenu>

      <AnimatePresence>
        {confirmOpen && <LogOutDialog key="dialog" redirectTo={signOutRedirect} onClose={() => setConfirmOpen(false)} />}
      </AnimatePresence>
    </>
  );
}
