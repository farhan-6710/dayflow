

export type TodoStatus = "pending" | "completed";

export type Todo = {
  id: string;
  user_id: string;
  title: string;
  description: string | null;
  status: TodoStatus;
  sort_order: number;
  created_at: string;
  updated_at: string;
};
