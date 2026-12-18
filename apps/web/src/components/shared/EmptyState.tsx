import DayflowImage from "@/components/shared/DayflowImage";
import Reveal from "@/components/shared/Reveal";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";
import type { DayflowImageName } from "@/constants/shared/dayflowImages";
import type { ReactNode } from "react";

type EmptyStateProps = {
  title: string;
  description: ReactNode;
  image?: DayflowImageName;
  action?: ReactNode;
  /** Drop the panel when the empty state already sits inside one. */
  bare?: boolean;
  className?: string;
};

export default function EmptyState({ title, description, image, action, bare = false, className }: EmptyStateProps) {
  const Wrapper = bare ? "div" : Reveal;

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
