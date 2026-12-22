import { Fragment } from "react";
import { Link } from "react-router";

import AssistantTypingText from "@/components/assistant/AssistantTypingText";

// Finds `[label](/path)` and `**bold**`
const MARKED_TEXT = /\[([^\]]+)\]\(([^)\s]+)\)|\*\*([^*]+)\*\*/g;

// One line of an answer, with its links and bold words
export default function AssistantInlineText({ text, onNavigate }) {
  const matches = [...text.matchAll(MARKED_TEXT)];

  // The plain text after the last link or bold word
  const lastMatch = matches.at(-1);
  const restStart = lastMatch ? lastMatch.index + lastMatch[0].length : 0;

  return (
    <>
      {matches.map((match, index) => {
        const [, label, href, bold] = match;
        const previous = matches[index - 1];
        const plainStart = previous ? previous.index + previous[0].length : 0;

        // Only pages of this app become links, so an answer can't send anyone to another site
        const isAppLink = href?.startsWith("/") && !href.startsWith("//");

        return (
          <Fragment key={match.index}>
            <AssistantTypingText text={text.slice(plainStart, match.index)} />
            {bold && <strong className="inline-block animate-stream-word font-semibold">{bold}</strong>}
            {!bold && isAppLink && (
              <Link
                to={href}
                onClick={onNavigate}
                className="animate-stream-word font-medium text-brand-text underline underline-offset-4 hover:text-foreground"
              >
                {label}
              </Link>
            )}
            {!bold && !isAppLink && <AssistantTypingText text={label} />}
          </Fragment>
        );
      })}
      <AssistantTypingText key={`rest-${restStart}`} text={text.slice(restStart)} />
    </>
  );
}
