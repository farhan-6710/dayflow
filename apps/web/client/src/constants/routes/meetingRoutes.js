/** A meeting's video call. One link for both people, so it belongs to neither portal. */
export const MEETING_PREFIX = "/meet";

export function buildMeetingPath(meetingId) {
  return `${MEETING_PREFIX}/${meetingId}`;
}
