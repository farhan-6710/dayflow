import { Router } from "express";

import { createNote, deleteNote, getNote, getNotes, reorderNotes, updateNote } from "../controllers/notesController";
import { searchNotes } from "../controllers/searchController";

// Addresses for project notes, under /notes
const router = Router();

router.get("/", getNotes);
router.get("/search", searchNotes);
router.get("/:id", getNote);
router.post("/", createNote);
router.put("/order", reorderNotes);
router.put("/:id", updateNote);
router.delete("/:id", deleteNote);

export default router;
