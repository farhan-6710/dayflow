import { Router } from "express";

import {
  createClientMessage,
  deleteClientMessage,
  getClientMessages,
  updateClientMessage,
} from "../controllers/clientMessagesController";

const router = Router();

router.get("/", getClientMessages);
router.post("/", createClientMessage);
router.put("/:id", updateClientMessage);
router.delete("/:id", deleteClientMessage);

export default router;
