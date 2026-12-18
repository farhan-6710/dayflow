import { lazy } from "react";
import type { RouteObject } from "react-router";

import {
  SITE_ABOUT_PATH,
  SITE_CONTACT_PATH,
  SITE_FEATURES_PATH,
  SITE_HOME_PATH,
  SITE_HOW_IT_WORKS_PATH,
} from "@/constants/routes/siteRoutes";
import SiteLayout from "@/components/site/layout/SiteLayout";
import RouteErrorPage from "@/pages/RouteErrorPage";

// Each page loads on its first visit
const HomePage = lazy(() => import("@/pages/site/HomePage"));
const FeaturesPage = lazy(() => import("@/pages/site/FeaturesPage"));
const HowItWorksPage = lazy(() => import("@/pages/site/HowItWorksPage"));
const AboutPage = lazy(() => import("@/pages/site/AboutPage"));
const ContactPage = lazy(() => import("@/pages/site/ContactPage"));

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
