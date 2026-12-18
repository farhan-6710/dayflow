import { MoreVertical, type LucideIcon } from "lucide-react";

import { Button } from "@/components/ui/button";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { stopDirectoryRowNav } from "@/utils/shared/directoryTableRow";

type RowAction = {
  label: string;
  icon: LucideIcon;
  destructive?: boolean;
  onSelect: () => void;
};

type RowActionsMenuProps = {
  label: string;
  actions: RowAction[];
};

/** Kebab menu for a list row. Clicks stay here (menu portals still bubble through React) so the row doesn't open. */
export default function RowActionsMenu({ label, actions }: RowActionsMenuProps) {
  return (
    <div onClick={stopDirectoryRowNav} onKeyDown={(event) => event.stopPropagation()}>
      <DropdownMenu modal={false}>
        <DropdownMenuTrigger asChild>
          <Button variant="ghost" size="icon-lg" className="text-muted-foreground" aria-label={label}>
            <MoreVertical aria-hidden="true" />
          </Button>
        </DropdownMenuTrigger>
        <DropdownMenuContent align="end">
          {actions.map(({ label: actionLabel, icon: Icon, destructive, onSelect }) => (
            <DropdownMenuItem
              key={actionLabel}
              variant={destructive ? "destructive" : "default"}
              onSelect={onSelect}
              className="data-[variant=destructive]:text-foreground data-[variant=destructive]:focus:text-foreground"
            >
              <Icon aria-hidden="true" />
              {actionLabel}
            </DropdownMenuItem>
          ))}
        </DropdownMenuContent>
      </DropdownMenu>
    </div>
  );
}
