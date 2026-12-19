import { toast } from "sonner";

// Shows a small message. type: "success", "error" or "info"
export function showToast(type, message, options) {
  toast[type](message, options);
}
