import axios from "axios";

import { supabase } from "@/services/supabase/supabaseClient";

// Every API request carries the signed-in user's login token, so the server knows who is asking
axios.interceptors.request.use(async (config) => {
  const { data } = await supabase.auth.getSession();
  if (data.session) config.headers.Authorization = `Bearer ${data.session.access_token}`;
  return config;
});

// A failed request throws an error with the server's own message, ready to show in a toast
axios.interceptors.response.use(undefined, (error) => {
  const message = error.response?.data?.error ?? "Couldn't reach the server. Check your connection and try again.";
  return Promise.reject(new Error(message, { cause: error }));
});
