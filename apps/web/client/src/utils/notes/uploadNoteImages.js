import { NOTE_IMAGE_MAX_BYTES, NOTE_IMAGE_TYPES } from "@/constants/notes/noteEditor";
import { createNoteImage } from "@/services/notes/noteImagesService";
import { showToast } from "@/utils/shared/showToast";

/** The image files in a paste, drop or file picker, or an empty list. */
export function imageFiles(list) {
  return Array.from(list ?? []).filter((file) => file.type.startsWith("image/"));
}

/** Puts `snippet` at `position` on a line of its own. */
export function insertOnOwnLine(text, position, snippet) {
  const at = Math.min(position, text.length);
  const before = at === 0 || text[at - 1] === "\n" ? "" : "\n";
  const after = text[at] === undefined || text[at] === "\n" ? "" : "\n";
  return `${text.slice(0, at)}${before}${snippet}${after}${text.slice(at)}`;
}

/** A file name that is safe inside Markdown image text: `![name](url)`. */
export function imageAltText(file) {
  return file.name.replace(/[[\]\n]/g, "").trim() || "image";
}

/**
 * Uploads each image in turn and hands its link to `onUploaded`. Files the bucket would refuse
 * (type or size) and failed uploads are skipped with a toast, so one bad file never stops the rest.
 */
export async function uploadNoteImages(files, onUploaded) {
  for (const file of files) {
    if (!NOTE_IMAGE_TYPES.includes(file.type)) {
      showToast("error", `${file.name} isn't a PNG, JPEG, GIF or WebP image.`);
      continue;
    }
    if (file.size > NOTE_IMAGE_MAX_BYTES) {
      showToast("error", `${file.name} is over 5 MB.`);
      continue;
    }
    try {
      const { url } = await createNoteImage(file);
      onUploaded(url, file);
    } catch (error) {
      console.error("Failed to upload note image:", error);
      showToast("error", `Couldn't upload ${file.name}. Try again.`);
    }
  }
}
