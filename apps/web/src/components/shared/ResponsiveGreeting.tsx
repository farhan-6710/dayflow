import { getGreeting } from "@/utils/shared/greeting";
import type { ReactNode } from "react";

type ResponsiveGreetingProps = {
  name: ReactNode;
};

/** "Hi" up to 640px wide, where a longer greeting crowds the name; the time of day above that. */
export default function ResponsiveGreeting({ name }: ResponsiveGreetingProps) {
  return (
    <>
      <span className="min-[641px]:hidden">Hi</span>
      <span className="hidden min-[641px]:inline">{getGreeting()}</span>, {name}
    </>
  );
}
