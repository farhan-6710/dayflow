// Gets a Google Meet link from our Google Apps Script (scripts/google-meet/Code.gs), which adds the meeting
// to the script owner's Google Calendar with a Meet. It can take a while, so the apps show a message meanwhile
const SCRIPT_URL = process.env.MEET_SCRIPT_URL;
const SCRIPT_SECRET = process.env.MEET_SCRIPT_SECRET;
const TIMEOUT_MS = 90_000;

// "2026-12-18" and "2:30 PM" as "2026-12-18T14:30:00", in the script owner's time zone
function toDateTime(date, time) {
  const [, hour, minute, period] = time.match(/^(\d{1,2}):(\d{2})\s*(AM|PM)$/i);
  const hour24 = (Number(hour) % 12) + (period.toUpperCase() === "PM" ? 12 : 0);
  return `${date}T${String(hour24).padStart(2, "0")}:${minute}:00`;
}

// The Meet link for a meeting. Throws with a message the apps show when there is none
export async function createMeetLink({ title, from_date, from_time, to_date, to_time }) {
  if (!SCRIPT_URL || !SCRIPT_SECRET) throw new Error("Google Meet links are not set up on the server yet.");

  try {
    // Apps Script answers through a redirect, which fetch follows
    const answer = await fetch(SCRIPT_URL, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        secret: SCRIPT_SECRET,
        title,
        start: toDateTime(from_date, from_time),
        end: toDateTime(to_date, to_time),
      }),
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
    const data = await answer.json();
    if (!data.meet_link) throw new Error(data.error ?? "No link in the answer");
    return data.meet_link;
  } catch (error) {
    console.error("Google Meet link failed:", error.message);
    throw new Error("Couldn't create the Google Meet link. Please try again.");
  }
}
