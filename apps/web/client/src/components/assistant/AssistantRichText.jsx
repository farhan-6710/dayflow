import { Fragment } from "react";

import AssistantInlineText from "@/components/assistant/AssistantInlineText";

const LIST_ITEM = /^\s*[-*]\s+/;

// The blinking cursor while an answer types out
function AssistantCaret() {
  return <span aria-hidden="true" className="ml-0.5 inline-block h-[1.05em] w-0.5 translate-y-[0.15em] animate-caret rounded-full bg-chart-1" />;
}

/** Renders the small markdown subset the assistant is told to use: paragraphs, "- " lists, bold, links. */
// streaming: true while the answer is still arriving: shows a blinking caret after the last word.
export default function AssistantRichText({ text, onNavigate, streaming = false }) {
  const blocks = text.split(/\n{2,}/);
  return (
    <div className="space-y-2">
      {blocks.map((block, blockIndex) => {
        const lines = block.split("\n").filter((line) => line.trim());
        
        // The caret follows the last word while the answer is still arriving
        const hasCaret = streaming && blockIndex === blocks.length - 1;
        if (lines.length && lines.every((line) => LIST_ITEM.test(line))) {
          return (
            <ul key={blockIndex} className="list-disc space-y-1 pl-5 marker:text-muted-foreground">
              {lines.map((line, lineIndex) => (
                <li key={lineIndex}>
                  <AssistantInlineText text={line.replace(LIST_ITEM, "")} onNavigate={onNavigate} />
                  {hasCaret && lineIndex === lines.length - 1 && <AssistantCaret />}
                </li>
              ))}
            </ul>
          );
        }
        return (
          <p key={blockIndex}>
            {lines.map((line, lineIndex) => (
              <Fragment key={lineIndex}>
                {lineIndex > 0 && <br />}
                <AssistantInlineText text={line} onNavigate={onNavigate} />
              </Fragment>
            ))}
            {hasCaret && <AssistantCaret />}
          </p>
        );
      })}
    </div>
  );
}
