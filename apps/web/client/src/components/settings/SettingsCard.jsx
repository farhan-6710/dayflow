import { CardArt } from "@/components/shared/Art";
import IconTile from "@/components/shared/IconTile";
import Reveal from "@/components/shared/Reveal";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// art: the drawing behind the heading, see CardArt
// The frame of every card on the settings page
export default function SettingsCard({ title, description, icon, art, children }) {
  return (
    <Reveal as="section" className={cn(panelClassName, "p-5")}>
      <CardArt name={art} />
      <div className="flex items-start gap-3">
        <IconTile icon={icon} />
        <div className="min-w-0">
          <h2 className="text-xl">{title}</h2>
          {description && (
            <p className="mt-1 text-sm text-muted-foreground text-pretty">{description}</p>
          )}
        </div>
      </div>
      <div className="mt-4">{children}</div>
    </Reveal>
  );
}
