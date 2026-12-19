import { Router } from "express";

import {
  createClient,
  deleteClient,
  getClient,
  getClients,
  givePortalAccess,
  removePortalAccess,
  updateClient,
} from "../controllers/clientsController";

// Addresses for clients, under /clients
const router = Router();

router.get("/", getClients);
router.get("/:id", getClient);
router.post("/", createClient);
router.put("/:id", updateClient);
router.put("/:id/portal-access", givePortalAccess);
router.delete("/:id/portal-access", removePortalAccess);
router.delete("/:id", deleteClient);

export default router;
