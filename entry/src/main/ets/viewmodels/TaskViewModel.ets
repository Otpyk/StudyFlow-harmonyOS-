import { StudyTask } from '../models/StudyTask';
import { TaskRepository } from '../data/repositories/TaskRepository';

/**
 * 任务页面 ViewModel：隔离页面与 Repository。
 */
export class TaskViewModel {
  getTasks(): Promise<StudyTask[]> {
    return TaskRepository.getAll();
  }

  createTask(task: StudyTask): Promise<void> {
    return TaskRepository.create(task);
  }

  updateTask(task: StudyTask): Promise<void> {
    return TaskRepository.update(task);
  }

  deleteTask(id: string): Promise<void> {
    return TaskRepository.delete(id);
  }

  updateStatus(id: string, status: string): Promise<void> {
    return TaskRepository.updateStatus(id, status);
  }
}
