/** Pure countdown state machine. All times are supplied by the caller in milliseconds. */
export class FocusClock {
  mode: string = 'focus';
  taskId: string = '';
  taskTitle: string = '';
  durationMs: number = 25 * 60000;
  state: string = 'idle';
  startAt: number = 0;
  endAt: number = 0;
  natural: boolean = false;
  private storedRemaining: number = 25 * 60000;
  private deadline: number = 0;

  configure(mode: string, minutes: number, taskId: string, taskTitle: string): boolean {
    if (this.state === 'running' || this.state === 'paused') {
      return false;
    }
    if ((mode !== 'focus' && mode !== 'break') || !Number.isInteger(minutes) || minutes < 1 || minutes > 120) {
      return false;
    }
    this.mode = mode;
    this.taskId = taskId;
    this.taskTitle = taskTitle;
    this.durationMs = minutes * 60000;
    this.storedRemaining = this.durationMs;
    this.deadline = 0;
    this.startAt = 0;
    this.endAt = 0;
    this.natural = false;
    this.state = 'idle';
    return true;
  }

  remaining(now: number): number {
    if (this.state === 'running') {
      return Math.max(0, Math.min(this.storedRemaining, this.deadline - now));
    }
    return this.storedRemaining;
  }

  start(now: number): boolean {
    if (this.state !== 'idle') {
      return false;
    }
    this.startAt = now;
    this.deadline = now + this.storedRemaining;
    this.state = 'running';
    return true;
  }

  pause(now: number): boolean {
    if (this.state !== 'running' || this.remaining(now) === 0) {
      return false;
    }
    this.storedRemaining = this.remaining(now);
    this.state = 'paused';
    return true;
  }

  resume(now: number): boolean {
    if (this.state !== 'paused') {
      return false;
    }
    this.deadline = now + this.storedRemaining;
    this.state = 'running';
    return true;
  }

  finish(now: number): boolean {
    if (this.state !== 'running' && this.state !== 'paused') {
      return false;
    }
    const left: number = this.remaining(now);
    this.natural = left === 0;
    this.endAt = this.natural && this.state === 'running' ? this.deadline : Math.max(this.startAt, now);
    this.storedRemaining = left;
    this.state = 'finished';
    return true;
  }

  elapsedSeconds(now: number): number {
    return Math.floor((this.durationMs - this.remaining(now)) / 1000);
  }
}
