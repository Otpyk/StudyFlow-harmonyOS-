/** 页面路由参数：用于在主页面和二级详情页之间传递业务数据。 */
export class RoutePayload {
  id: string = '';
  title: string = '';
  subtitle: string = '';
  description: string = '';

  constructor(id: string, title: string, subtitle: string, description: string) {
    this.id = id;
    this.title = title;
    this.subtitle = subtitle;
    this.description = description;
  }
}
