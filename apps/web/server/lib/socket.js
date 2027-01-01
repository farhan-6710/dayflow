import { Server } from "socket.io";

import { verifyLogin } from "./verifyLogin";

// The live connection to the browsers: it delivers new chat messages.
// Everything that is saved goes through the normal API
export const io = new Server({ maxHttpBufferSize: 100_000 });

// Only signed-in users may connect
io.use(async (socket, next) => {
  try {
    const login = await verifyLogin(socket.handshake.auth.token);
    if (!login) return next(new Error("Sign in to continue."));
    socket.data.userId = login.sub;
    next();
  } catch (error) {
    console.error(error);
    next(new Error("Something went wrong. Please try again."));
  }
});

// Every tab of a user joins the room named after their id, so sending to a user reaches all their tabs
io.on("connection", (socket) => {
  socket.join(socket.data.userId);
});
