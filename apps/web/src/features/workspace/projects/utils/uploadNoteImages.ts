import { NOTE_IMAGE_MAX_BYTES, NOTE_IMAGE_TYPES } from "@/features/workspace/projects/constants/noteEditor";
import { uploadNoteImage } from "@/services/noteImagesService";
import { showToast } from "@/shared/utils/showToast";

/** The image files in a paste, drop or file picker, or an empty list. */
export function imageFiles(list: FileList | null | undefined): File[] {
  return Array.from(list ?? []).filter((file) => file.type.startsWith("image/"));
}

/** Puts `snippet` at `position` on a line of its own. */
export function insertOnOwnLine(text: string, position: number, snippet: string): string {
  const at = Math.min(position, text.length);
  const before = at === 0 || text[at - 1] === "\n" ? "" : "\n";
  const after = text[at] === undefined || text[at] === "\n" ? "" : "\n";
  return `${text.slice(0, at)}${before}${snippet}${after}${text.slice(at)}`;
}

/** A file name that is safe inside Markdown image text: `![name](url)`. */
export function imageAltText(file: File): string {
  return file.name.replace(/[[\]\n]/g, "").trim() || "image";
}

/**
 * Uploads each image in turn and hands its link to `onUploaded`. Files the bucket would refuse
 * (type or size) and failed uploads are skipped with a toast, so one bad file never stops the rest.
 */
export async function uploadNoteImages(
  userId: string,
  files: File[],
  onUploaded: (url: string, file: File) => void,
): Promise<void> {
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
      onUploaded(await uploadNoteImage(userId, file), file);
    } catch (error) {
      console.error("Failed to upload note image:", error);
      showToast("error", `Couldn't upload ${file.name}. Try again.`);
    }
  }
}
