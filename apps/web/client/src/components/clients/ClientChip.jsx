import { avatarStyle } from "@/constants/shared/avatarColors";
import { cn } from "@/lib/utils";

/** The first letter of a client in a circle of its colour, as a project has its folder. */
export default function ClientChip({ client, className }) {
  return (
    <span
      aria-hidden="true"
      style={avatarStyle(client.color_hex)}
      className={cn(
        "inline-flex size-9 shrink-0 items-center justify-center rounded-full select-none",
        className,
      )}
    >
      {client.company_name.charAt(0).toUpperCase()}
    </span>
  );
}
