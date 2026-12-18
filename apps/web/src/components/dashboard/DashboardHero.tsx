import { format } from "date-fns";

import DateFilters from "@/components/shared/DateFilters";
import ResponsiveGreeting from "@/components/shared/ResponsiveGreeting";
import Reveal from "@/components/shared/Reveal";
import { DEMO_ACCOUNT } from "@/constants/auth/demoAccount";
import { useUserDisplay } from "@/hooks/auth/useUserDisplay";
import type { DateFilter } from "@/types/shared/dateFilters";

type DashboardHeroProps = {
  filter: DateFilter;
  onFilterChange: (filter: DateFilter) => void;
};

// The greeting with today's date, and the date filters beside it
export default function DashboardHero({ filter, onFilterChange }: DashboardHeroProps) {
  const { displayName, email } = useUserDisplay();
  const name = email === DEMO_ACCOUNT.email ? "Demo User" : displayName;

  return (
    <div className="mb-6 flex min-w-0 flex-col gap-4 xl:flex-row xl:items-center xl:justify-between">
      <div className="min-w-0">
        <Reveal kind="hero">
          <h1 className="text-3xl leading-tight text-balance sm:text-4xl">
            <ResponsiveGreeting name={<span className="text-chart-1">{name}</span>} />
          </h1>
        </Reveal>
        <Reveal kind="hero" className="text-muted-foreground">
          {format(new Date(), "EEEE, MMMM d")}
        </Reveal>
      </div>
      <div className="min-w-0 shrink-0">
        <DateFilters filter={filter} onChange={onFilterChange} />
      </div>
    </div>
  );
}
