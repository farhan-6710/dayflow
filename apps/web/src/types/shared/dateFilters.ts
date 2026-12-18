import type { DateFilterPeriodId } from "@/constants/shared/dateFilters";

export type DateFilter =
  | { mode: "all" }
  | { mode: "period"; period: DateFilterPeriodId }
  | { mode: "range"; from: Date; to: Date };
