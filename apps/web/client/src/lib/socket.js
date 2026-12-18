import { io } from "socket.io-client";

import { BASE } from "@/constants/API";
import { freshToken } from "@/lib/axios";
import { getSession } from "@/lib/session";

const RETRY_MS = 5_000;

// The live connection to the server, for chat and meetings. Closed until a screen that needs it opens it,
// and every (re)connection brings a login token that is still valid
export const socket = io(BASE, {
  autoConnect: false,
  auth: (send) => freshToken().then((token) => send({ token }), () => send({})),
});

// Lost connections are retried by Socket.IO itself, but not one the server refused
socket.on("connect_error", () => {
  if (socket.active) return;
  setTimeout(() => {
    if (socket.hasListeners("connect") && getSession()) socket.connect();
  }, RETRY_MS);
});
