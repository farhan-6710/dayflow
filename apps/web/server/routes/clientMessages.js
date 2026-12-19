import { Router } from "express";

import {
  createClientMessage,
  deleteClientMessage,
  getClientMessages,
  updateClientMessage,
} from "../controllers/clientMessagesController";

// Addresses for the freelancer's private notes about a client, under /client-messages
const router = Router();

router.get("/", getClientMessages);
router.post("/", createClientMessage);
router.put("/:id", updateClientMessage);
router.delete("/:id", deleteClientMessage);

export default router;
