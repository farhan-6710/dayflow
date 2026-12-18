import type { ReactNode } from "react";

import AuthBrandPanel from "@/components/auth/AuthBrandPanel";
import DayFlowLogo from "@/components/shared/DayFlowLogo";
import ThemeToggle from "@/components/shared/ThemeToggle";
import { BRAND_NAME, brandManifest } from "@/constants/brand/brandManifest";
import type { AuthPortalConfig } from "@/types/auth/authPortalConfig";

type AuthShellLayoutProps = {
  config: AuthPortalConfig;
  children: ReactNode;
};

export default function AuthShellLayout({ config, children }: AuthShellLayoutProps) {
  return (
    <div className="relative grid min-h-svh overflow-x-clip bg-background text-foreground lg:grid-cols-[1.1fr_1fr]">
      <AuthBrandPanel config={config} />
      <main className="flex min-w-0 flex-col p-4 sm:p-6">
        <div className="flex items-center justify-between lg:justify-end">
          <div className="flex items-center gap-2.5 lg:hidden">
            <DayFlowLogo className="size-10" />
            <span className="min-w-0 leading-none">
              <span className="block truncate text-xl">{BRAND_NAME}</span>
              <span className="-mt-1 block truncate text-[11px] text-muted-foreground">
                {brandManifest.portals[config.portal].subtitle}
              </span>
            </span>
          </div>
          <ThemeToggle />
        </div>
        <div className="flex flex-1 items-center justify-center py-8">
          <div className="w-full max-w-sm">{children}</div>
        </div>
      </main>
    </div>
  );
}
