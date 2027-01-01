const SHUTTER_EASE = [0.76, 0, 0.24, 1];

/** First load, with the same timings as on mobile. Shutters start closed and open after 1s. */
export const OPENING_ANIMATION = {
  MOUNT_CONTENT_DELAY_MS: 1000,
  // Page entrances start 500ms into the 800ms opening, when the shutters are mostly open.
  RELEASE_ENTRANCES_DELAY_MS: 1500,
  CLEANUP_DELAY_MS: 2500,

  SHUTTER: {
    DURATION: 0.8,
    DELAY: 1.0,
    EASE: SHUTTER_EASE,
  },

  MARK: {
    lineWidthDelay: 0.35,
    lineDuration: 0.5,
    lineOpacityDelay: 1.0,
    logoEnterDuration: 0.5,
    ringDelay: 0.25,
    ringDuration: 0.7,
    logoExitDelay: 1.0,
    logoExitDuration: 0.3,
  },
};

/** Moving to another page: the shutters close, then open on the new page. */
export const PAGE_TRANSITION_ANIMATION = {
  // Opening sequence
  SHUTTER_OPEN_DELAY_MS: 600,
  CLEANUP_DELAY_MS: 2000,
  // Page entrances start 250ms into the 400ms opening, when the shutters are mostly open.
  RELEASE_ENTRANCES_DELAY_MS: 850,

  // Navigation runs once the shutters have closed.
  ROUTER_PUSH_DELAY_MS: 300,

  SHUTTER: {
    DURATION: 0.4,
    EASE: SHUTTER_EASE,
  },

  MARK: {
    lineWidthDelay: 0.3,
    lineDuration: 0.2,
    lineOpacityDelay: 0.5,
    logoEnterDuration: 0.5,
    ringDelay: 0.1,
    ringDuration: 0.4,
    logoExitDelay: 0.5,
    logoExitDuration: 0.3,
  },
};
