import DayflowImage from "@/components/shared/DayflowImage";
import FadeIn from "@/components/shared/FadeIn";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// bare: drop the panel when the empty state already sits inside one.
export default function EmptyState({ title, description, image, action, bare = false, className }) {
  const Wrapper = bare ? "div" : FadeIn;

  return (
    <Wrapper
      className={cn(
        "flex flex-col items-center px-6 py-12 text-center",
        !bare && panelClassName,
        className,
      )}
    >
      {image && <DayflowImage name={image} className="mb-4 size-20" />}
      <h2 className="text-xl">{title}</h2>
      <p className="mt-1.5 max-w-sm text-sm text-muted-foreground text-pretty">{description}</p>
      {action && <div className="mt-5">{action}</div>}
    </Wrapper>
  );
}
