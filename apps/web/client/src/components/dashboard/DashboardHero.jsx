import { format } from "date-fns";

import { BannerWaves, BannerGlowLine } from "@/components/shared/BackgroundArt";
import DateFilters from "@/components/shared/DateFilters";
import ResponsiveGreeting from "@/components/shared/ResponsiveGreeting";
import FadeIn from "@/components/shared/FadeIn";
import { DEMO_ACCOUNT } from "@/constants/auth/demoAccount";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { useSignedInUser } from "@/hooks/auth/useSignedInUser";
import { cn } from "@/lib/utils";

// The greeting with today's date, and the date filters beside it
export default function DashboardHero({ filter, onFilterChange }) {
  const { displayName, email } = useSignedInUser();
  const name = email === DEMO_ACCOUNT.email ? "Demo User" : displayName;

  return (
    <div
      className={cn(
        panelClassName,
        "mb-4 flex min-w-0 flex-col gap-4 p-5 sm:px-6 xl:flex-row xl:items-center xl:justify-between",
      )}
    >
      <BannerWaves />
      <BannerGlowLine />
      <div className="min-w-0">
        <FadeIn kind="hero">
          <h1 className="text-3xl leading-tight text-balance sm:text-4xl">
            <ResponsiveGreeting name={<span className="text-brand-gradient">{name}</span>} />
          </h1>
        </FadeIn>
        <FadeIn kind="hero" className="text-muted-foreground">
          {format(new Date(), "EEEE, MMMM d")}
        </FadeIn>
      </div>
      <div className="min-w-0 shrink-0">
        <DateFilters filter={filter} onChange={onFilterChange} />
      </div>
    </div>
  );
}
