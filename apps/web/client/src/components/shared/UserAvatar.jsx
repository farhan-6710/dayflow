import { useState } from "react";

import { cn } from "@/lib/utils";

/**
 * Google avatar CDNs often reject requests with a localhost Referer, so the
 * referrer is dropped; initials cover true load failures.
 */
export default function UserAvatar({ src, initials, alt = "", className }) {
  const [failedSrc, setFailedSrc] = useState(null);

  if (!src || src === failedSrc) {
    return (
      <span
        aria-hidden={alt === "" ? true : undefined}
        className={cn(
          "flex shrink-0 items-center justify-center rounded-full bg-primary text-xs text-primary-foreground",
          className,
        )}
      >
        {initials}
      </span>
    );
  }

  return (
    <img
      src={src}
      alt={alt}
      referrerPolicy="no-referrer"
      onError={() => setFailedSrc(src)}
      className={cn("shrink-0 rounded-full object-cover", className)}
    />
  );
}
