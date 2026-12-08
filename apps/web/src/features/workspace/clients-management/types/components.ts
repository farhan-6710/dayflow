import type { useClientsManagement } from "@/features/workspace/clients-management/hooks/useClientsManagement";
import type { Client, Project } from "@/shared/types/types";

import type { ClientChatMessage } from "@/features/workspace/clients-management/types/types";

export type ClientsTableProps = {
  page: ReturnType<typeof useClientsManagement>;
};

export type ClientsTableRowProps = {
  client: Client;
  /** 1-based place in the filtered, sorted list, shown as the row number. */
  position: number;
  onEdit: (client: Client) => void;
  onDelete: (client: Client) => void;
};

export type ClientDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  /** Null creates a new client. */
  client: Client | null;
  onSaved: (client: Client) => void;
  /** Edit only: opens the delete confirmation flow. */
  onDelete?: (client: Client) => void;
};

export type ClientSummaryProps = {
  client: Client;
};

export type ClientProjectsSectionProps = {
  projects: Project[];
  canAdd: boolean;
  onAdd: () => void;
};

export type ClientChatProps = {
  clientId: string;
  clientLabel: string;
  messages: ClientChatMessage[];
  onMessagesChange: (update: (messages: ClientChatMessage[]) => ClientChatMessage[]) => void;
};

export type ClientChatMessageRowProps = {
  message: ClientChatMessage;
  clientLabel: string;
  isOwn: boolean;
  disabled: boolean;
  onEdit: (message: ClientChatMessage) => void;
  onDelete: (message: ClientChatMessage) => void;
};
