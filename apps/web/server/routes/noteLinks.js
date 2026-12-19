import { Router } from "express";

import { createNoteLink, deleteNoteLink, getNoteLinks, updateNoteLink } from "../controllers/noteLinksController";

// Addresses for the links of a note, under /note-links
const router = Router();

router.get("/", getNoteLinks);
router.post("/", createNoteLink);
router.put("/:id", updateNoteLink);
router.delete("/:id", deleteNoteLink);

export default router;
