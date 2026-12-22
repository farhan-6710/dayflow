import { NavLink } from "react-router";

import SlidingTabIndicator from "@/components/shared/SlidingTabIndicator";
import { SITE_HOME_PATH } from "@/constants/routes/siteRoutes";
import { SITE_NAV_LINKS } from "@/constants/site/siteNav";
import { cn } from "@/lib/utils";

function linkClass(mobile, active) {
  return cn(
    "relative isolate rounded-md outline-none transition-colors duration-250 hover:text-foreground focus-visible:ring-[3px] focus-visible:ring-ring/50",
    mobile ? "block px-3 py-2.5 hover:bg-background" : "py-2 text-[0.95rem]",
    !mobile &&
      !active &&
      "after:absolute after:-bottom-0.5 after:left-0 after:h-0.5 after:w-0 after:rounded-full after:bg-brand-gradient after:transition-[width] after:duration-250 hover:after:w-full",
    active ? "text-foreground" : "text-muted-foreground",
    mobile && active && "bg-background",
  );
}

/** Main site links with the orange active underline (desktop) or a stacked list (mobile). */
export default function HeaderNavLinks({ mobile = false, onNavigate }) {
  return (
    <ul className={cn("m-0 list-none p-0", mobile ? "flex flex-col gap-1" : "flex items-center gap-6")}>
      {SITE_NAV_LINKS.map(({ label, to }) => (
        <li key={to}>
          <NavLink to={to} end={to === SITE_HOME_PATH} onClick={onNavigate} className={({ isActive }) => linkClass(mobile, isActive)}>
            {({ isActive }) => (
              <>
                {label}
                {isActive && !mobile && (
                  <SlidingTabIndicator id="site-nav" radius={999} className="top-auto -bottom-0.5 h-0.5 bg-brand-gradient" />
                )}
              </>
            )}
          </NavLink>
        </li>
      ))}
    </ul>
  );
}
