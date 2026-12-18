import { Server } from "socket.io";

import { handleMeeting } from "./meetingRooms";
import { verifyLogin } from "./verifyLogin";

// The live connection to the browsers: it delivers new chat messages and connects the two sides of a meeting.
// Everything that is saved goes through the normal API
export const io = new Server({ maxHttpBufferSize: 100_000 });

// Only signed-in users may connect
io.use(async (socket, next) => {
  try {
    const userId = await verifyLogin(socket.handshake.auth.token);
    if (!userId) return next(new Error("Sign in to continue."));
    socket.data.userId = userId;
    next();
  } catch (error) {
    console.error(error);
    next(new Error("Something went wrong. Please try again."));
  }
});

// Every tab of a user joins the room named after their id, so sending to a user reaches all their tabs
io.on("connection", (socket) => {
  socket.join(socket.data.userId);
  handleMeeting(socket);
});
