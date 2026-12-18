import { Link } from "react-router";

import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

/** The app's Button as an in-app link; `xl` is eatrrite's larger call-to-action size. */
export default function SiteLinkButton({ to, variant = "default", size = "lg", className, children }) {
  return (
    <Button asChild variant={variant} size="lg" className={cn(size === "xl" && "h-11 px-7 text-[0.95rem]", className)}>
      <Link to={to}>{children}</Link>
    </Button>
  );
}
