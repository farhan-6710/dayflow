import axios from "axios";

import { API_URL } from "@/constants/API";

export async function fetchTodos() {
  const res = await axios({
    url: API_URL.GET_TODOS.url,
    method: API_URL.GET_TODOS.type,
  });
  return res.data;
}

export async function createTodo(payload) {
  const res = await axios({
    url: API_URL.CREATE_TODO.url,
    method: API_URL.CREATE_TODO.type,
    data: payload,
  });
  return res.data;
}

export async function updateTodo(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_TODO.url}/${id}`,
    method: API_URL.UPDATE_TODO.type,
    data: payload,
  });
  return res.data;
}

export async function updateTodoStatus(id, payload) {
  const res = await axios({
    url: `${API_URL.UPDATE_TODO_STATUS.url}/${id}`,
    method: API_URL.UPDATE_TODO_STATUS.type,
    data: payload,
  });
  return res.data;
}

// ids: every id in the new order, first to last
export async function reorderTodos(ids) {
  const res = await axios({
    url: API_URL.REORDER_TODOS.url,
    method: API_URL.REORDER_TODOS.type,
    data: { ids },
  });
  return res.data;
}

export async function deleteTodo(id) {
  const res = await axios({
    url: `${API_URL.DELETE_TODO.url}/${id}`,
    method: API_URL.DELETE_TODO.type,
  });
  return res.data;
}
