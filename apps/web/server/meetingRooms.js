import { findMeeting } from "./controllers/activityMeetingsController";

const roomOf = (meetingId) => `meeting:${meetingId}`;

// Whether someone's microphone, camera and shared screen are on. Anything else in the message is dropped
const cleanMedia = (media) => ({ mic: media?.mic === true, camera: media?.camera === true, screen: media?.screen === true });

// Lets the two people of a meeting find each other. Video and sound go straight from browser to browser (WebRTC);
// the server only passes on the messages that set up that connection
export function handleMeeting(socket) {
  // Join a meeting. Answers with the other person, or null when nobody else is there yet
  socket.on("meeting:join", async (data, answer) => {
    if (typeof answer !== "function") return;
    try {
      const meeting = await findMeeting(data?.meeting_id, socket.data.userId);
      if (!meeting) return answer({ error: "Meeting not found." });
      if (meeting.status === "completed") return answer({ error: "This meeting is completed." });
      if (!socket.connected) return;

      const room = roomOf(meeting.id);
      const others = [...(socket.nsp.adapter.rooms.get(room) ?? [])]
        .filter((id) => id !== socket.id)
        .map((id) => socket.nsp.sockets.get(id));

      // The same person in another tab: the newest tab takes over
      others
        .filter((other) => other.data.userId === socket.data.userId)
        .forEach((other) => {
          other.leave(room);
          other.emit("meeting:replaced");
        });

      socket.data.room = room;
      socket.data.person = { name: meeting.my_name, media: cleanMedia(data.media) };
      socket.join(room);
      socket.to(room).emit("meeting:peer-joined", socket.data.person);

      const peer = others.find((other) => other.data.userId !== socket.data.userId);
      answer({ peer: peer?.data.person ?? null });
    } catch (error) {
      console.error(error);
      answer({ error: "Couldn't join the meeting. Please try again." });
    }
  });

  // Pass a message on to the other person, only from someone who is in the meeting
  const passOn = (event, data) => {
    if (socket.rooms.has(socket.data.room)) socket.to(socket.data.room).emit(event, data);
  };

  // Connection details of one browser, meant for the other
  socket.on("meeting:signal", (signal) => passOn("meeting:signal", signal));

  // Microphone, camera or shared screen switched on or off
  socket.on("meeting:media", (media) => {
    if (!socket.data.person) return;
    socket.data.person = { ...socket.data.person, media: cleanMedia(media) };
    passOn("meeting:media", socket.data.person.media);
  });

  // Left, closed the tab or lost the connection
  socket.on("disconnecting", () => passOn("meeting:peer-left"));
}
