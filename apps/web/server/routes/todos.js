import { Router } from "express";

import {
  createTodo,
  deleteTodo,
  getTodos,
  reorderTodos,
  updateTodo,
  updateTodoStatus,
} from "../controllers/todosController";

const router = Router();

router.get("/", getTodos);
router.post("/", createTodo);
router.put("/order", reorderTodos);
router.put("/:id", updateTodo);
router.patch("/:id", updateTodoStatus);
router.delete("/:id", deleteTodo);

export default router;
