export type TaskCompletionData = {
  points: { day: string; primary: number; compare: number }[];
  primaryLabel: string;
  compareLabel: string;
  primaryDays: number;
  primaryTotal: number;
  compareTotal: number;
  growthPercent: number | null;
};
