import axios from "axios";

import { API_URL } from "@/constants/API";

export async function fetchTodos() {
  const res = await axios({
    url: API_URL.GET_TODOS.url,
    method: API_URL.GET_TODOS.type,
  });
  return res.data;
}

export async function createTodo(input) {
  const res = await axios({
    url: API_URL.CREATE_TODO.url,
    method: API_URL.CREATE_TODO.type,
    data: input,
  });
  return res.data;
}

export async function updateTodo(id, input) {
  const res = await axios({
    url: `${API_URL.UPDATE_TODO.url}/${id}`,
    method: API_URL.UPDATE_TODO.type,
    data: input,
  });
  return res.data;
}

export async function updateTodoStatus(id, status) {
  const res = await axios({
    url: `${API_URL.UPDATE_TODO_STATUS.url}/${id}`,
    method: API_URL.UPDATE_TODO_STATUS.type,
    data: { status },
  });
  return res.data;
}

// Save the order of these todos, first to last
export async function reorderTodos(ids) {
  await axios({
    url: API_URL.REORDER_TODOS.url,
    method: API_URL.REORDER_TODOS.type,
    data: { ids },
  });
}

export async function deleteTodo(id) {
  await axios({
    url: `${API_URL.DELETE_TODO.url}/${id}`,
    method: API_URL.DELETE_TODO.type,
  });
}
