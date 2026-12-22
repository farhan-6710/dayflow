// DayFlow Meet Links: makes a Google Meet link for an online DayFlow meeting.
// The DayFlow server sends { secret, title, start, end } (times such as "2026-12-18T14:30:00" in this
// script's time zone). The script adds the meeting to its owner's Google Calendar with a Meet, and
// answers { meet_link }, or { error } when it can't.

// Answers the DayFlow server
function doPost(e) {
  try {
    const request = JSON.parse(e.postData.contents);
    const secret = PropertiesService.getScriptProperties().getProperty('SECRET');
    if (!secret || request.secret !== secret) return answer({ error: 'Not allowed.' });
    return answer({ meet_link: createMeetLink(request) });
  } catch (error) {
    return answer({ error: String(error) });
  }
}

// Adds the meeting to the calendar with a Google Meet, and returns its link
function createMeetLink(request) {
  const timeZone = Session.getScriptTimeZone();
  let event = Calendar.Events.insert(
    {
      summary: request.title || 'DayFlow meeting',
      start: { dateTime: request.start, timeZone: timeZone },
      end: { dateTime: request.end, timeZone: timeZone },
      conferenceData: {
        createRequest: { requestId: Utilities.getUuid(), conferenceSolutionKey: { type: 'hangoutsMeet' } },
      },
    },
    'primary',
    { conferenceDataVersion: 1 },
  );

  // Google can take a few seconds to finish the Meet
  for (let tries = 0; tries < 10 && !event.hangoutLink; tries++) {
    Utilities.sleep(1000);
    event = Calendar.Events.get('primary', event.id);
  }
  if (!event.hangoutLink) throw new Error('Google did not make a Meet link.');
  return event.hangoutLink;
}

// Sends an answer as JSON
function answer(body) {
  return ContentService.createTextOutput(JSON.stringify(body)).setMimeType(ContentService.MimeType.JSON);
}

// Run once in the editor: Google asks for the calendar permission, and the log shows a test link
function tryIt() {
  const start = new Date(Date.now() + 60 * 60 * 1000);
  const format = (date) => Utilities.formatDate(date, Session.getScriptTimeZone(), "yyyy-MM-dd'T'HH:mm:ss");
  const link = createMeetLink({
    title: 'DayFlow test meeting',
    start: format(start),
    end: format(new Date(start.getTime() + 30 * 60 * 1000)),
  });
  console.log(link);
}
