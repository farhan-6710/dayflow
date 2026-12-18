import { useMemo, type ReactNode } from "react";

import { ClientPortalContext } from "@/providers/clientPortalContext";
import type { Client } from "@/types/clients/client";

export default function ClientPortalProvider({
  client,
  children,
}: {
  client: Client;
  children: ReactNode;
}) {
  const value = useMemo(() => ({ client }), [client]);
  return <ClientPortalContext.Provider value={value}>{children}</ClientPortalContext.Provider>;
}
