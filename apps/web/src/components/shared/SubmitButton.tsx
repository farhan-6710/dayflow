import { Loader2 } from "lucide-react";

import { Button } from "@/components/ui/button";
import type { ReactNode } from "react";

type SubmitButtonProps = {
  loading?: boolean;
  disabled?: boolean;
  variant?: "default" | "outline";
  className?: string;
  children: ReactNode;
};

/* Projects */

export default function SubmitButton({ loading, disabled, variant, className, children }: SubmitButtonProps) {
  return (
    <Button type="submit" size="lg" variant={variant} disabled={loading || disabled} className={className}>
      {loading && <Loader2 className="animate-spin" aria-hidden="true" />}
      {children}
    </Button>
  );
}
