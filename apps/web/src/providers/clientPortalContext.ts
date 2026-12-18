import { createContext } from "react";

import type { Client } from "@/types/clients/client";

export const ClientPortalContext = createContext<{ client: Client } | null>(null);
