import Reveal from "@/components/shared/Reveal";
import { cn } from "@/lib/utils";

// leading: sits left of the heading and description, such as a project chip. Then everything is centred on one line.
export default function PageHeader({ leading, heading, description, actions }) {
  return (
    <header className="mb-6 min-w-0">
      <div className={cn("flex min-w-0 flex-col gap-4 sm:flex-row sm:justify-between", leading ? "sm:items-center" : "sm:items-start")}>
        <div className="flex min-w-0 items-center gap-4">
          {leading && (
            <Reveal kind="hero" className="shrink-0">
              {leading}
            </Reveal>
          )}
          <div className="min-w-0">
            <Reveal kind="hero">
              <h1 className="text-3xl leading-tight text-balance sm:text-4xl">{heading}</h1>
            </Reveal>
            {description && (
              <Reveal kind="hero" className="mt-2 max-w-2xl text-muted-foreground text-pretty">
                {description}
              </Reveal>
            )}
          </div>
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
