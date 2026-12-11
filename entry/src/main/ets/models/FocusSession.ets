/** Matches the existing focus_sessions table; taskTitle is obtained by joining tasks. */
export class FocusSession {
  id: string;
  taskId: string;
  taskTitle: string;
  startAt: number;
  endAt: number;
  durationMinutes: number;
  completed: boolean;

  constructor(id: string, taskId: string, taskTitle: string, startAt: number, endAt: number,
    durationMinutes: number, completed: boolean) {
    this.id = id;
    this.taskId = taskId;
    this.taskTitle = taskTitle;
    this.startAt = startAt;
    this.endAt = endAt;
    this.durationMinutes = durationMinutes;
    this.completed = completed;
  }
}
