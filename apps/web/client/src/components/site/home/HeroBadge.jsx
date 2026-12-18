import { ArrowRight, Sparkles } from "lucide-react";
import { Link } from "react-router";

import { BRAND_ASSISTANT_NAME } from "@/constants/brand/brandManifest";
import { WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";

/** Small pill above the headline pointing at the AI assistant, with a live dot. */
export default function HeroBadge() {
  return (
    <Link
      to={WORKSPACE_DASHBOARD_PATH}
      className="group inline-flex items-center gap-2 rounded-full border border-border bg-card/80 py-1.5 pr-3 pl-2 text-sm text-muted-foreground backdrop-blur-sm transition-colors outline-none hover:border-chart-1/40 hover:text-foreground focus-visible:ring-[3px] focus-visible:ring-ring/50"
    >
      <span className="relative flex size-2" aria-hidden="true">
        <span className="absolute inline-flex size-full animate-ping rounded-full bg-chart-1 opacity-60" />
        <span className="relative inline-flex size-2 rounded-full bg-chart-1" />
      </span>
      <Sparkles className="size-3.5 text-chart-1" aria-hidden="true" />
      Meet {BRAND_ASSISTANT_NAME}, your AI assistant
      <ArrowRight className="size-3.5 transition-transform duration-300 group-hover:translate-x-0.5" aria-hidden="true" />
    </Link>
  );
}
