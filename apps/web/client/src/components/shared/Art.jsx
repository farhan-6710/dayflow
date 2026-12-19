import { cn } from "@/lib/utils";

const ART_PATH = "/images/dayflow/art";

/** Fades a drawing out downwards, so it never runs into the rows. */
const FADE_DOWN = "linear-gradient(to bottom, #000 50%, transparent)";
/** Fades a drawing out to the left, away from the words. */
const FADE_LEFT = "linear-gradient(to left, #000 25%, transparent)";

const TONE_CLASS = {
  neutral: "bg-foreground opacity-60",
  brand: "bg-brand",
  success: "bg-success",
};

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
export function BannerArt({ className }) {
  return <Art name="banner-waves" className={cn("inset-y-0 right-0 w-full max-w-4xl rounded-r-xl bg-foreground", className)} fade={FADE_LEFT} />;
}

/** What a panel is about, behind the right of its heading. */
// name: a `card-*.svg`, such as "tasks"
// besideButton: moves it left of a wide button in the corner. Phones have no room for that, so it hides there
export function CardArt({ name, besideButton = false }) {
  return (
    <Art
      name={`card-${name}`}
      className={cn("top-0 h-18 w-45 bg-foreground", besideButton ? "right-32 hidden sm:block" : "right-0 rounded-tr-xl")}
      fade={FADE_DOWN}
    />
  );
}

/**
 * A chart shape behind a number, in the colour of its icon. name: "line" for a total, "rings" for what is
 * done or active, "bars" for what is open, "dots" for a group or what is off.
 */
export function StatArt({ name, tone = "neutral" }) {
  return <Art name={`stat-${name}`} className={cn("inset-y-0 right-0 w-3/5 max-w-60 rounded-r-xl", TONE_CLASS[tone])} fade={FADE_LEFT} />;
}

/** Soft waves along the bottom of a large panel. */
export function PanelWaves() {
  return <Art name="table-waves" className="inset-x-0 bottom-0 h-40 max-h-1/2 rounded-b-xl bg-foreground" />;
}
