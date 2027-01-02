import { useState } from "react";
import { Check, LayoutDashboard, Users } from "lucide-react";

import { CLIENT_PORTAL_DASHBOARD_PATH } from "@/constants/routes/clientPortalRoutes";
import { WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";
import BlurIn from "@/components/site/motion/BlurIn";
import SiteLinkButton from "@/components/site/section/SiteLinkButton";
import { brandManifest } from "@/constants/brand/brandManifest";
import SlidingTabIndicator from "@/components/shared/SlidingTabIndicator";
import DayflowImage from "@/components/shared/DayflowImage";
import TabFadeIn from "@/components/shared/TabFadeIn";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

const PORTALS = [
  { key: "workspace", icon: LayoutDashboard, art: "illo-auth-workspace", to: WORKSPACE_DASHBOARD_PATH },
  { key: "client", icon: Users, art: "illo-auth-client", to: CLIENT_PORTAL_DASHBOARD_PATH },
];

// What a portal can do, as a list with check marks
function PortalFeatures({ features }) {
  return (
    <ul className="m-0 grid list-none gap-2.5 p-0">
      {features.map((feature) => (
        <li key={feature.name} className="flex items-start gap-2 text-sm text-foreground">
          <Check className="mt-1 size-4 shrink-0 text-chart-1" aria-hidden="true" />
          <span>
            {feature.name}: <span className="text-muted-foreground">{feature.description}</span>
          </span>
        </li>
      ))}
    </ul>
  );
}

// The text beside the art: the portal's icon, title, description, features and link
function PortalDetails({ portal }) {
  const copy = brandManifest.portals[portal.key];
  const Icon = portal.icon;

  return (
    <div className="flex flex-col gap-5">
      <div className="flex size-12 items-center justify-center rounded-full bg-chart-1/15 text-chart-1">
        <Icon className="size-5" aria-hidden="true" />
      </div>
      <h3 className="m-0 font-heading text-2xl text-foreground">{copy.label}</h3>
      <p className="m-0 leading-relaxed text-muted-foreground">{copy.description}</p>
      <PortalFeatures features={copy.features} />
      <SiteLinkButton to={portal.to} className="mt-2 self-start">Open {copy.name}</SiteLinkButton>
    </div>
  );
}

/** Eatrrite's program tabs: one tab per portal and a detail panel beside its art. */
export default function PortalTabs() {
  const [active, setActive] = useState(0);
  const portal = PORTALS[active];

  return (
    <>
      <BlurIn delay={0.1} className="mt-10 flex flex-wrap justify-center gap-2 sm:gap-3" role="tablist" aria-label="Portals">
        {PORTALS.map((item, index) => {
          const TabIcon = item.icon;
          return (
            <Button
              key={item.key}
              type="button"
              role="tab"
              aria-selected={index === active}
              size="lg"
              variant="outline"
              onClick={() => setActive(index)}
              className={cn("relative isolate", index === active && "text-primary-foreground")}
            >
              {index === active && <SlidingTabIndicator id="portal" className="btn-3d -inset-px [--face:var(--primary)]" />}
              <TabIcon aria-hidden="true" />
              {brandManifest.portals[item.key].name}
            </Button>
          );
        })}
      </BlurIn>
      <BlurIn delay={0.15} className="mt-8">
        <div role="tabpanel" className="rounded-xl border border-border bg-card p-6 md:p-8">
          <TabFadeIn tab={active} className="grid gap-8 md:grid-cols-2 lg:gap-10">
            <PortalDetails portal={portal} />
            <div className="relative flex min-h-56 items-center justify-center overflow-hidden rounded-lg bg-background p-6 sm:min-h-72">
              <DayflowImage name={portal.art} className="h-full max-h-80 w-auto" />
            </div>
          </TabFadeIn>
        </div>
      </BlurIn>
    </>
  );
}
