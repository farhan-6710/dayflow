import { useState } from "react";
import { AnimatePresence, m } from "framer-motion";
import { Link } from "react-router";
import { LayoutDashboard, Menu, X } from "lucide-react";

import HeaderNavLinks from "@/components/site/layout/HeaderNavLinks";
import DayFlowLogo from "@/components/shared/DayFlowLogo";
import ThemeToggle from "@/components/shared/ThemeToggle";
import { Button } from "@/components/ui/button";
import { SITE_HOME_PATH } from "@/constants/routes/siteRoutes";
import { HEADER_EASE } from "@/constants/site/siteMotion";
import { BRAND_NAME } from "@/constants/brand/brandManifest";
import { WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";
import { useScrolled } from "@/hooks/site/useScrolled";
import { cn } from "@/lib/utils";

const transition = { duration: 0.45, ease: HEADER_EASE };

/** Full-width bar at the top; once the page scrolls it shrinks into a floating rounded pill. */
const BAR = { maxWidth: 1240, marginTop: 0, paddingTop: 14, paddingBottom: 14, borderRadius: 0 };
const PILL = { maxWidth: 1100, marginTop: 12, paddingTop: 8, paddingBottom: 8, borderRadius: 20 };

/** Header call to action. The workspace is guarded, so signed-out visitors land on its sign-in page. */
function WorkspaceButton({ className, onClick }) {
  return (
    <Button asChild size="lg" className={className}>
      <Link to={WORKSPACE_DASHBOARD_PATH} onClick={onClick}>
        <LayoutDashboard aria-hidden="true" />
        Open Workspace
      </Link>
    </Button>
  );
}

/** Menu and close icons crossfade with a blur. */
function MenuToggle({ open, onToggle }) {
  const icon = "absolute size-6 transition-all duration-300";
  return (
    <button
      type="button"
      aria-label={open ? "Close menu" : "Open menu"}
      aria-expanded={open}
      onClick={onToggle}
      className="relative flex size-11 cursor-pointer items-center justify-center rounded-lg text-foreground transition-colors outline-none hover:bg-background focus-visible:ring-[3px] focus-visible:ring-ring/50 lg:hidden"
    >
      <Menu className={cn(icon, open ? "opacity-0 blur-md" : "opacity-100 blur-0")} aria-hidden="true" />
      <X className={cn(icon, open ? "opacity-100 blur-0" : "opacity-0 blur-md")} aria-hidden="true" />
    </button>
  );
}

// The top bar of the public website
export default function Header() {
  const scrolled = useScrolled();
  const [open, setOpen] = useState(false);
  const close = () => setOpen(false);

  return (
    <header className="sticky top-0 z-40 flow-root px-2">
      <m.div
        aria-hidden="true"
        className="absolute inset-0 -z-10 border-b border-border bg-card"
        animate={{ opacity: scrolled ? 0 : 1 }}
        transition={transition}
      />
      <m.nav
        aria-label="Main"
        className={cn(
          "mx-auto w-full border px-4 transition-[background-color,border-color,box-shadow] duration-500 sm:px-5",
          scrolled
            ? cn("border-border shadow-lg backdrop-blur-xl backdrop-saturate-150", open ? "bg-card/95" : "bg-card/70")
            : "border-transparent bg-transparent",
        )}
        initial={false}
        animate={scrolled ? PILL : BAR}
        transition={transition}
      >
        <div className="flex items-center justify-between gap-5">
          <Link to={SITE_HOME_PATH} onClick={close} className="flex shrink-0 items-center gap-2.5 rounded-md outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50">
            <DayFlowLogo className="size-10" />
            <span className="font-heading text-xl text-foreground">{BRAND_NAME}</span>
          </Link>
          <div className="hidden lg:block">
            <HeaderNavLinks />
          </div>
          <div className="flex items-center gap-2">
            <ThemeToggle />
            <div className="hidden lg:block">
              <WorkspaceButton />
            </div>
            <MenuToggle open={open} onToggle={() => setOpen((value) => !value)} />
          </div>
        </div>
        <AnimatePresence initial={false}>
          {open && (
            <m.div
              key="menu"
              className="overflow-hidden lg:hidden"
              initial={{ height: 0, opacity: 0, filter: "blur(6px)" }}
              animate={{ height: "auto", opacity: 1, filter: "blur(0px)" }}
              exit={{ height: 0, opacity: 0, filter: "blur(6px)" }}
              transition={transition}
            >
              <div className="mt-3 flex flex-col gap-3 border-t border-border pt-3 pb-1">
                <HeaderNavLinks mobile onNavigate={close} />
                <WorkspaceButton className="w-full" onClick={close} />
              </div>
            </m.div>
          )}
        </AnimatePresence>
      </m.nav>
    </header>
  );
}
