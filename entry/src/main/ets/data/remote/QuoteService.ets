import { http } from '@kit.NetworkKit';

export class QuoteResult {
  text: string;
  status: string;
  source: string;
  constructor(text: string, status: string, source: string) {
    this.text = text;
    this.status = status;
    this.source = source;
  }
}

/** One daily request on success, manually refreshable with a 10-second cooldown. */
export class QuoteService {
  private cache: string = '';
  private cacheDay: string = '';
  private lastAttempt: number = 0;
  private pending: Promise<QuoteResult> | null = null;

  private fallback(): QuoteResult {
    if (this.cache.length > 0) {
      return new QuoteResult(this.cache, '获取失败 · 使用本次运行缓存', '一言 · hitokoto.cn');
    }
    return new QuoteResult('把大目标拆成今天能够完成的一小步。', '获取失败 · 使用离线文案', '拾光 · 本地文案');
  }

  async getQuote(force: boolean): Promise<QuoteResult> {
    const ongoing = this.pending;
    if (ongoing !== null) { return await ongoing; }
    const now: number = Date.now();
    if (!force && this.cache.length > 0 && this.cacheDay === new Date().toDateString()) {
      return new QuoteResult(this.cache, '今日缓存', '一言 · hitokoto.cn');
    }
    if (now - this.lastAttempt < 10000) {
      if (this.cache.length > 0) {
        return new QuoteResult(this.cache, '刷新间隔为 10 秒', '一言 · hitokoto.cn');
      }
      return new QuoteResult('把大目标拆成今天能够完成的一小步。', '请稍后重试（10 秒间隔）', '拾光 · 本地文案');
    }
    this.lastAttempt = now;
    const job = this.fetchQuote();
    this.pending = job;
    try {
      return await job;
    } finally {
      this.pending = null;
    }
  }

  private async fetchQuote(): Promise<QuoteResult> {
    let request: http.HttpRequest | null = null;
    try {
      request = http.createHttp();
      const options: http.HttpRequestOptions = {
        method: http.RequestMethod.GET,
        expectDataType: http.HttpDataType.STRING,
        usingCache: false,
        connectTimeout: 8000,
        readTimeout: 8000
      };
      const response: http.HttpResponse = await request.request(
        'https://v1.hitokoto.cn/?c=d&c=k&encode=text&charset=utf-8&max_length=60', options);
      const body = response.result;
      if (response.responseCode !== 200 || typeof body !== 'string') { return this.fallback(); }
      const quote: string = body.trim();
      if (quote.length === 0 || quote.length > 200 || quote.startsWith('<') || quote.startsWith('{')) {
        return this.fallback();
      }
      this.cache = quote;
      this.cacheDay = new Date().toDateString();
      return new QuoteResult(quote, '网络获取成功', '一言 · hitokoto.cn');
    } catch (error) {
      return this.fallback();
    } finally {
      if (request !== null) {
        request.destroy();
      }
    }
  }
}

export const quoteService: QuoteService = new QuoteService();
