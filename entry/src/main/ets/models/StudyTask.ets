/**
 * 学习任务实体。
 * 字段与 RDB tasks 表一一对应，页面不直接拼接 SQL。
 */
export class StudyTask {
  id: string = '';
  title: string = '';
  subject: string = '';
  priority: string = '普通';
  status: string = '待完成';
  dueAt: string = '';
  description: string = '';
  createdAt: number = 0;
  updatedAt: number = 0;

  constructor(
    id: string,
    title: string,
    subject: string,
    priority: string,
    status: string,
    dueAt: string,
    description: string,
    createdAt: number,
    updatedAt: number
  ) {
    this.id = id;
    this.title = title;
    this.subject = subject;
    this.priority = priority;
    this.status = status;
    this.dueAt = dueAt;
    this.description = description;
    this.createdAt = createdAt;
    this.updatedAt = updatedAt;
  }
}
