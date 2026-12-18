import type { ReactNode } from "react";

export default function SatelliteIconTile({ children }: { children: ReactNode }) {
  return <span className="flex size-8 flex-none items-center justify-center rounded-lg bg-chart-1/12 text-chart-1">{children}</span>;
}
