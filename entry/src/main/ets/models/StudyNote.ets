/**
 * 学习笔记实体。
 * tags 使用逗号分隔的普通字符串，避免引入额外序列化依赖。
 */
export class StudyNote {
  id: string = '';
  title: string = '';
  content: string = '';
  category: string = '未分类';
  tags: string = '';
  createdAt: number = 0;
  updatedAt: number = 0;

  constructor(
    id: string,
    title: string,
    content: string,
    category: string,
    tags: string,
    createdAt: number,
    updatedAt: number
  ) {
    this.id = id;
    this.title = title;
    this.content = content;
    this.category = category;
    this.tags = tags;
    this.createdAt = createdAt;
    this.updatedAt = updatedAt;
  }
}
