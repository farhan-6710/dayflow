import { cn } from "@/lib/utils";

const ART_PATH = "/images/dayflow/art";

/** Fades a drawing out to the left, away from the words. */
const FADE_LEFT = "linear-gradient(to left, #000 25%, transparent)";

// The drawing is a mask over a theme colour, so it follows light and dark mode.
// It sits behind the content of the panel around it (`panelClassName`)
function Art({ name, className, fade }) {
  const layers = [`url(${ART_PATH}/${name}.svg)`, ...(fade ? [fade] : [])];

  return (
    <span
      aria-hidden="true"
      data-shimmer-ignore
      style={{ maskImage: layers.join(", "), maskSize: "100% 100%", maskRepeat: "no-repeat", maskComposite: "intersect" }}
      className={cn("pointer-events-none absolute -z-10", className)}
    />
  );
}

/** Faint waves behind the top of a page, as on mobile. */
export function BannerWaves({ className }) {
  return <Art name="banner-waves" className={cn("inset-y-0 right-0 w-full max-w-4xl rounded-r-xl bg-foreground", className)} fade={FADE_LEFT} />;
}

/** A thin glowing thread that rises to the right along the bottom of a banner, below its words. */
export function BannerGlowLine() {
  return (
    <span aria-hidden="true" data-shimmer-ignore className="pointer-events-none absolute inset-0 -z-10 drop-shadow-(--brand-glow)">
      <Art name="banner-thread" className="right-0 bottom-0 h-10 w-full max-w-4xl bg-brand-gradient" fade={FADE_LEFT} />
    </span>
  );
}

/** The same waves over the whole screen, still, behind every page of both portals. */
export function PageWaves() {
  return <Art name="page-waves" className="inset-0 bg-foreground opacity-60 dark:opacity-40" />;
}

/** Soft waves along the bottom of a large panel. */
export function PanelWaves() {
  return <Art name="table-waves" className="inset-x-0 bottom-0 h-40 max-h-1/2 rounded-b-xl bg-foreground" />;
}

/** Behind the assistant: the day's dial rises over hills, and a thread flows through it, like the assistant's own mark. */
export function AssistantBackground() {
  const place = "inset-x-0 bottom-0 h-105";

  return (
    <>
      <Art name="assistant-dial" className={cn(place, "bg-brand-gradient opacity-45")} />
      <Art name="assistant-hills" className={cn(place, "bg-foreground")} />
      <span aria-hidden="true" className="pointer-events-none absolute inset-0 -z-10 opacity-80 drop-shadow-(--brand-glow)">
        <Art name="assistant-thread" className={cn(place, "bg-brand-gradient")} />
      </span>
    </>
  );
}
