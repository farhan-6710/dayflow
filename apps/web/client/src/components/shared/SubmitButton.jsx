import { Loader2 } from "lucide-react";

import { Button } from "@/components/ui/button";

// The main button of a form. Shows a spinner while saving
export default function SubmitButton({ loading, disabled, variant, className, children }) {
  return (
    <Button type="submit" size="lg" variant={variant} disabled={loading || disabled} className={className}>
      {loading && <Loader2 className="animate-spin" aria-hidden="true" />}
      {children}
    </Button>
  );
}
