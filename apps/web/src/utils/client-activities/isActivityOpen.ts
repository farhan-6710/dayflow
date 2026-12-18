import type { ClientActivityStatus } from "@/types/client-activities/clientActivity";

export function isActivityOpen(status: ClientActivityStatus): boolean {
  return status !== "completed";
}
