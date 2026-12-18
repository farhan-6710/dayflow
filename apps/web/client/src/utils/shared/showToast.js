import { toast } from "sonner";

export function showToast(type, message, options) {
  toast[type](message, options);
}
