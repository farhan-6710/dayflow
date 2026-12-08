import { Tabs, TabsList, TabsTrigger } from "@/shared/ui/tabs";
import type { LucideIcon } from "lucide-react";

type UnderlineTabsProps<T extends string> = {
  label: string;
  value: T;
  onChange: (value: T) => void;
  options: { value: T; label: string; count?: number; icon?: LucideIcon }[];
};

/** Section and status tabs: plain text with an underline on the active one (shadcn `line` variant). */
export function UnderlineTabs<T extends string>({ label, value, onChange, options }: UnderlineTabsProps<T>) {
  return (
    // Radix reports a plain string; it is always one of `options`.
    <Tabs value={value} onValueChange={(next) => onChange(next as T)} className="min-w-0 gap-0">
      <TabsList aria-label={label} variant="line" size="lg" className="flex-wrap justify-start">
        {options.map(({ value: optionValue, label: optionLabel, count, icon: Icon }) => (
          <TabsTrigger key={optionValue} value={optionValue} className="group flex-none font-normal">
            {Icon ? <Icon className="size-4" aria-hidden="true" /> : null}
            {optionLabel}
            {count === undefined ? null : (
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
