import TypedText from "@/components/site/faux/TypedText";

const TYPED_EMAIL = "you@studio.com";

export default function SignUpScene({ step }: { step: number }) {
  const typed = step >= 1;
  return (
    <div className="grid w-full gap-2">
      <div className="rounded-md border border-border bg-card px-2.5 py-2 text-[13px] text-foreground">
        <TypedText text={TYPED_EMAIL} run={typed} />
      </div>
      <span className="justify-self-start rounded-md bg-primary px-3 py-1.5 text-xs text-primary-foreground">Create workspace</span>
    </div>
  );
}
