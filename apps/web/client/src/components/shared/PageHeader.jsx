import { BannerArt, BannerThread } from "@/components/shared/Art";
import Reveal from "@/components/shared/Reveal";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

/** The banner on top of every page: its title on a card with faint waves, as on mobile. */
// aside: stays at the right of the title, on phones too, such as the stack of projects
// leading: sits left of the heading and description, such as a project chip. Then everything is centred on one line.
export default function PageHeader({ leading, heading, description, aside, actions }) {
  return (
    <header className={cn(panelClassName, "mb-4 min-w-0 p-5 sm:px-6")}>
      <BannerArt />
      <BannerThread />
      <div className={cn("flex min-w-0 flex-col gap-4 sm:flex-row sm:justify-between", leading ? "sm:items-center" : "sm:items-start")}>
        <div className="flex min-w-0 flex-1 items-center gap-4">
          {leading && (
            <Reveal kind="hero" className="shrink-0">
              {leading}
            </Reveal>
          )}
          <div className="min-w-0 flex-1">
            <Reveal kind="hero">
              <h1 className="text-3xl leading-tight text-balance sm:text-4xl">{heading}</h1>
            </Reveal>
            {description && (
              <Reveal kind="hero" className="mt-2 max-w-2xl text-muted-foreground text-pretty">
                {description}
              </Reveal>
            )}
          </div>
          {aside && (
            <Reveal kind="hero" className="shrink-0">
              {aside}
            </Reveal>
          )}
        </div>
        {actions && (
          <Reveal kind="hero" className="flex shrink-0 flex-wrap items-center gap-2">
            {actions}
          </Reveal>
        )}
      </div>
    </header>
  );
}
