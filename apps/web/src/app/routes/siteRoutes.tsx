import type { RouteObject } from "react-router";

import {
  SITE_ABOUT_PATH,
  SITE_CONTACT_PATH,
  SITE_FEATURES_PATH,
  SITE_HOME_PATH,
  SITE_HOW_IT_WORKS_PATH,
} from "@/app/constants/siteRoutes";
import { lazyRoutePage } from "@/app/lazyRoute";
import { SiteLayout } from "@/features/site/layouts/SiteLayout";
import { RouteErrorPage } from "@/shared/pages/RouteErrorPage";

const HomePage = lazyRoutePage(() => import("@/features/site/pages/HomePage"), "HomePage");
const FeaturesPage = lazyRoutePage(() => import("@/features/site/pages/FeaturesPage"), "FeaturesPage");
const HowItWorksPage = lazyRoutePage(() => import("@/features/site/pages/HowItWorksPage"), "HowItWorksPage");
const AboutPage = lazyRoutePage(() => import("@/features/site/pages/AboutPage"), "AboutPage");
const ContactPage = lazyRoutePage(() => import("@/features/site/pages/ContactPage"), "ContactPage");

/** The public website: `/`, `/features`, `/how-it-works`, `/about`, `/contact`. */
export const siteRoute: RouteObject = {
  path: SITE_HOME_PATH,
  element: <SiteLayout />,
  errorElement: <RouteErrorPage />,
  children: [
    { index: true, element: <HomePage /> },
    { path: SITE_FEATURES_PATH, element: <FeaturesPage /> },
    { path: SITE_HOW_IT_WORKS_PATH, element: <HowItWorksPage /> },
    { path: SITE_ABOUT_PATH, element: <AboutPage /> },
    { path: SITE_CONTACT_PATH, element: <ContactPage /> },
  ],
};
