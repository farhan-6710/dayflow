import { useEffect, useRef } from "react";
import { MailCheck } from "lucide-react";

import { Button } from "@/components/ui/button";

// Shown after sign-up, in place of the form. email: where the confirmation link was sent
export default function CheckInbox({ email, onChangeEmail }) {
  const headingRef = useRef(null);

  // The form just went away, so move the focus here. Screen readers then read the new heading
  useEffect(() => {
    headingRef.current.focus();
  }, []);

  return (
    <section className="text-center">
      <span className="mx-auto grid size-14 place-items-center rounded-full border border-border bg-card">
        <MailCheck className="size-6 text-success" aria-hidden="true" />
      </span>
      <h1 ref={headingRef} tabIndex={-1} className="mt-6 text-3xl leading-tight text-balance outline-none sm:text-4xl">
        Check your inbox
      </h1>
      <p className="mt-3 text-muted-foreground text-pretty">
        We sent a confirmation link to
        <strong className="block font-medium wrap-anywhere text-foreground">{email}</strong>
      </p>
      <p className="mt-3 text-sm text-muted-foreground text-pretty">
        Open it in this browser to finish creating your account. If you don&apos;t see it, check your spam folder.
      </p>
      <Button type="button" variant="outline" size="lg" className="mt-8 w-full" onClick={onChangeEmail}>
        Use a different email
      </Button>
    </section>
  );
}
