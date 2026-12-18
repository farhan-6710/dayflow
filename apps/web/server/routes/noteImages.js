import express, { Router } from "express";

import { createNoteImage } from "../controllers/noteImagesController";

const router = Router();

// The same types and size as the bucket allows
const readImage = express.raw({ type: ["image/png", "image/jpeg", "image/gif", "image/webp"], limit: "5mb" });

router.post("/", readImage, createNoteImage);

export default router;
