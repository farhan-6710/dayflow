import { useId } from "react";

import SlidingTabIndicator from "@/components/shared/SlidingTabIndicator";
import { Tabs, TabsList, TabsTrigger } from "@/components/ui/tabs";

/** Section and status tabs: plain text with an underline on the active one that slides along (shadcn `line` variant). */
export default function UnderlineTabs({ label, value, onChange, options }) {
  const groupId = useId();

  return (
    <Tabs value={value} onValueChange={onChange} className="min-w-0 gap-0">
      <TabsList aria-label={label} variant="line" size="lg" className="flex-wrap justify-start">
        {options.map(({ value: optionValue, label: optionLabel, count, icon: Icon }) => (
          <TabsTrigger
            key={optionValue}
            value={optionValue}
            // These tabs filter or switch what is on the page, so there is no tab panel to point at
            aria-controls={undefined}
            className="group flex-none font-normal max-sm:px-2.5"
          >
            {optionValue === value && (
              <SlidingTabIndicator id={groupId} radius={999} className="inset-x-0 top-auto -bottom-px h-0.5 bg-brand-gradient" />
            )}
            {Icon && <Icon className="size-4" aria-hidden="true" />}
            {optionLabel}
            {count !== undefined && (
              <span className="inline-flex min-w-5 items-center justify-center rounded-full bg-muted px-1.5 py-0.5 text-center text-xs tabular-nums group-data-[state=active]:bg-foreground/10 group-data-[state=active]:text-foreground">
                {count}
              </span>
            )}
          </TabsTrigger>
        ))}
      </TabsList>
    </Tabs>
  );
}
