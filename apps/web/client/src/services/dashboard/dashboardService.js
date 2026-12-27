import axios from "axios";

import { API_URL } from "@/constants/API";

// Get the numbers on the dashboard's cards
// from and to: only for what was created on these days
export async function fetchDashboardStats({ from, to } = {}) {
  const res = await axios({
    url: API_URL.GET_DASHBOARD_STATS.url,
    method: API_URL.GET_DASHBOARD_STATS.type,
    params: { from, to },
  });
  return res.data;
}

// Get how many tasks were completed on each day of the last 12 months
export async function fetchTaskCompletion() {
  const res = await axios({
    url: API_URL.GET_TASK_COMPLETION.url,
    method: API_URL.GET_TASK_COMPLETION.type,
  });
  return res.data;
}

// Get this week's numbers
export async function fetchWeeklyInsights() {
  const res = await axios({
    url: API_URL.GET_WEEKLY_INSIGHTS.url,
    method: API_URL.GET_WEEKLY_INSIGHTS.type,
  });
  return res.data;
}

// Get how many client tasks and meetings are open
export async function fetchActivitySnapshot() {
  const res = await axios({
    url: API_URL.GET_ACTIVITY_SNAPSHOT.url,
    method: API_URL.GET_ACTIVITY_SNAPSHOT.type,
  });
  return res.data;
}

// Get the numbers on the Analytics page
export async function fetchAnalyticsStats() {
  const res = await axios({
    url: API_URL.GET_ANALYTICS_STATS.url,
    method: API_URL.GET_ANALYTICS_STATS.type,
  });
  return res.data;
}
