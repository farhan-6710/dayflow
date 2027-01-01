import { createElement } from "react";
import { renderToString } from "react-dom/server";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, expect, test, vi } from "vitest";

import ClientPrivateNoteForm from "@/components/clients/ClientPrivateNoteForm";
import { UnsavedChangesContext } from "@/providers/unsavedChangesContext";

// Keeps what the form gives its text field, so a test can press a key in it without a browser
const field = vi.hoisted(() => ({ props: null }));
vi.mock("@/components/ui/textarea", () => ({
  Textarea: (props) => {
    field.props = props;
    return null;
  },
}));

// Press Enter in the form. True when that saves the note
function pressEnter({ shiftKey = false, isComposing = false }) {
  const preventDefault = vi.fn();
  field.props.onKeyDown({ key: "Enter", shiftKey, nativeEvent: { isComposing }, preventDefault });
  return preventDefault.mock.calls.length > 0;
}

beforeEach(() => {
  const form = createElement(ClientPrivateNoteForm, { clientId: "client", editing: null, onDone: () => {} });
  const withForms = createElement(UnsavedChangesContext, { value: {} }, form);
  renderToString(createElement(QueryClientProvider, { client: new QueryClient() }, withForms));
});

test("Enter saves a private note", () => {
  expect(pressEnter({})).toBe(true);
});

test("Shift and Enter adds a line", () => {
  expect(pressEnter({ shiftKey: true })).toBe(false);
});

test("the Enter that picks a Japanese or Chinese word does not save the note", () => {
  expect(pressEnter({ isComposing: true })).toBe(false);
});
