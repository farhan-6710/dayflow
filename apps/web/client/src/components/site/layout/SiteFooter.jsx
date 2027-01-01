import { Link } from "react-router";

import DayFlowLogo from "@/components/shared/DayFlowLogo";
import BlurIn from "@/components/site/motion/BlurIn";
import { BRAND_DESCRIPTION, BRAND_NAME, BRAND_TAGLINE, brandManifest } from "@/constants/brand/brandManifest";
import { SUPPORT_URL } from "@/constants/layout/support";
import { CLIENT_PORTAL_DASHBOARD_PATH } from "@/constants/routes/clientPortalRoutes";
import { SITE_HOME_PATH } from "@/constants/routes/siteRoutes";
import { WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";
import { DESKTOP_RELEASES_URL, SITE_NAV_LINKS } from "@/constants/site/siteNav";

const link = "text-sm text-muted-foreground transition-colors hover:text-foreground";

const PORTAL_LINKS = [
  { label: "Workspace", to: WORKSPACE_DASHBOARD_PATH },
  { label: brandManifest.portals.client.name, to: CLIENT_PORTAL_DASHBOARD_PATH },
];

function SiteFooterTitle({ children }) {
  return <h3 className="m-0 font-heading text-base text-foreground">{children}</h3>;
}

/** Four columns on the deeper paper, then the copyright line. */
export default function SiteFooter() {
  return (
    <footer className="border-t border-border bg-sidebar">
      <div className="site-container grid gap-10 py-14 md:grid-cols-2 lg:grid-cols-4 lg:gap-8">
        <BlurIn className="flex flex-col gap-4">
          <Link to={SITE_HOME_PATH} className="flex items-center gap-2.5 self-start">
            <DayFlowLogo className="size-10" />
            <span className="font-heading text-xl text-foreground">{BRAND_NAME}</span>
          </Link>
          <p className="m-0 max-w-xs text-sm leading-relaxed text-muted-foreground">{BRAND_DESCRIPTION}</p>
        </BlurIn>
        <BlurIn delay={0.06}>
          <SiteFooterTitle>Quick links</SiteFooterTitle>
          <ul className="mt-4 mb-0 grid list-none gap-2.5 p-0">
            {SITE_NAV_LINKS.map(({ label, to }) => (
              <li key={to}><Link className={link} to={to}>{label}</Link></li>
            ))}
          </ul>
        </BlurIn>
        <BlurIn delay={0.12}>
          <SiteFooterTitle>Portals</SiteFooterTitle>
          <ul className="mt-4 mb-0 grid list-none gap-2.5 p-0">
            {PORTAL_LINKS.map(({ label, to }) => (
              <li key={to}><Link className={link} to={to}>{label}</Link></li>
            ))}
            <li><a className={link} href={DESKTOP_RELEASES_URL} target="_blank" rel="noopener noreferrer">Desktop app</a></li>
          </ul>
        </BlurIn>
        <BlurIn delay={0.18}>
          <SiteFooterTitle>Get in touch</SiteFooterTitle>
          <ul className="mt-4 mb-0 grid list-none gap-2.5 p-0">
            <li><a className={link} href={SUPPORT_URL} target="_blank" rel="noopener noreferrer">Help and support</a></li>
            <li><a className={link} href={`${SUPPORT_URL}/new`} target="_blank" rel="noopener noreferrer">Suggest a feature</a></li>
          </ul>
        </BlurIn>
      </div>
      <div className="border-t border-border">
        <div className="site-container flex flex-col gap-2 py-5 text-xs text-muted-foreground sm:flex-row sm:items-center sm:justify-between">
          <p className="m-0">&copy; {new Date().getFullYear()} {BRAND_NAME}. All rights reserved.</p>
          <p className="m-0">{BRAND_TAGLINE}</p>
        </div>
      </div>
    </footer>
  );
}
