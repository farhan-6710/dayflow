import IconTile from "@/components/shared/IconTile";
import FadeIn from "@/components/shared/FadeIn";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// The frame of every card on the settings page
// isDemoAccount: switches off what is in the card and says why
export default function SettingsCard({ title, description, icon, isDemoAccount, children }) {
  return (
    <FadeIn as="section" className={cn(panelClassName, "p-5")}>
      <div className="flex items-start gap-3">
        <IconTile icon={icon} />
        <div className="min-w-0">
          <h2 className="text-xl">{title}</h2>
          {description && (
            <p className="mt-1 text-sm text-muted-foreground text-pretty">{description}</p>
          )}
        </div>
      </div>
      {isDemoAccount && (
        <p className="mt-4 rounded-lg border border-border bg-muted/40 px-3 py-2 text-sm text-pretty">
          The demo account can&apos;t be changed.
        </p>
      )}
      <fieldset disabled={isDemoAccount} className="mt-4 min-w-0">
        {children}
      </fieldset>
    </FadeIn>
  );
}
