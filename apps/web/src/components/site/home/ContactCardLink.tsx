import { ArrowUpRight } from "lucide-react";
import { Link } from "react-router";

import type { ContactCard } from "@/types/site/site";

export default function ContactCardLink({ card }: { card: ContactCard }) {
  const className = "mt-4 inline-flex items-center gap-1.5 text-sm text-foreground underline-offset-4 hover:underline";
  const content = (
    <>
      {card.label}
      <ArrowUpRight className="size-4 text-chart-1" aria-hidden="true" />
    </>
  );
  return card.external ? (
    <a className={className} href={card.href} target="_blank" rel="noopener noreferrer">{content}</a>
  ) : (
    <Link className={className} to={card.href}>{content}</Link>
  );
}
