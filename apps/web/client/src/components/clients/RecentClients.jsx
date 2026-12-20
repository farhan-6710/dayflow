import { formatDistanceToNow } from "date-fns";
import { Clock } from "lucide-react";
import { Link } from "react-router";

import ClientChip from "@/components/clients/ClientChip";
import PanelHeading from "@/components/shared/PanelHeading";
import Reveal from "@/components/shared/Reveal";
import { buildClientPath } from "@/constants/routes/workspaceRoutes";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// The clients that changed last, as a short way back to them
export default function RecentClients({ clients }) {
  return (
    <Reveal as="section" className={cn(panelClassName, "min-w-0 p-5")}>
      <PanelHeading icon={Clock} title="Recently updated" />
      <ul className="mt-2">
        {clients.map((client) => (
          <li key={client.id} className="border-b border-border last:border-b-0">
            <Link
              to={buildClientPath(client.id)}
              className="-mx-2 flex items-center gap-3 rounded-lg px-2 py-2.5 outline-none hover:bg-accent focus-visible:ring-[3px] focus-visible:ring-ring/50"
            >
              <ClientChip client={client} />
              <span className="min-w-0 flex-1">
                <span className="block truncate">{client.company_name}</span>
                <span className="block text-sm text-muted-foreground">
                  {formatDistanceToNow(new Date(client.updated_at), { addSuffix: true })}
                </span>
              </span>
            </Link>
          </li>
        ))}
      </ul>
    </Reveal>
  );
}
