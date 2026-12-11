import { FocusClock } from './FocusClock';
import { FocusSession } from '../models/FocusSession';
import { FocusRepository } from '../data/repositories/FocusRepository';

/** One instance per application process, independent of the selected tab. */
export class FocusTimerService {
  private clock: FocusClock = new FocusClock();
  private intervalId: number = -1;
  private sessionId: string = '';
  private pendingRecord: FocusSession | null = null;
  private persistence: string = 'none';
  private revision: number = 0;

  getMode(): string { return this.clock.mode; }
  getTaskId(): string { return this.clock.taskId; }
  getTaskTitle(): string { return this.clock.taskTitle; }
  getDurationSeconds(): number { return this.clock.durationMs / 1000; }
  getState(): string { return this.clock.state; }
  getPersistence(): string { return this.persistence; }
  getRevision(): number { return this.revision; }
  isNaturalEnd(): boolean { return this.clock.natural; }
  getRemainingSeconds(): number { return Math.ceil(this.clock.remaining(Date.now()) / 1000); }

  canConfigure(): boolean {
    return this.clock.state !== 'running' && this.clock.state !== 'paused' &&
      this.persistence !== 'saving' && this.persistence !== 'failed';
  }

  configure(mode: string, minutes: number, taskId: string, taskTitle: string): void {
    if (!this.canConfigure()) { return; }
    if (this.clock.configure(mode, minutes, taskId, taskTitle)) {
      this.persistence = 'none';
      this.pendingRecord = null;
    }
  }

  start(): void {
    const now: number = Date.now();
    if (this.clock.start(now)) {
      this.sessionId = 'FOCUS-' + now.toString() + '-' + Math.floor(Math.random() * 1000000000).toString();
      this.ensureTick();
    }
  }

  pause(): void {
    this.refresh();
    if (this.clock.pause(Date.now())) { this.stopTick(); }
  }

  resume(): void {
    if (this.clock.resume(Date.now())) { this.ensureTick(); }
  }

  finish(): void {
    if (this.clock.finish(Date.now())) { this.onFinished(); }
  }

  refresh(): void {
    const now: number = Date.now();
    if (this.clock.state === 'running' && this.clock.remaining(now) === 0) {
      if (this.clock.finish(now)) { this.onFinished(); }
    }
  }

  private ensureTick(): void {
    if (this.intervalId !== -1) { return; }
    this.intervalId = setInterval(() => { this.refresh(); }, 250);
  }

  private stopTick(): void {
    if (this.intervalId !== -1) {
      clearInterval(this.intervalId);
      this.intervalId = -1;
    }
  }

  private onFinished(): void {
    this.stopTick();
    // Breaks are deliberately excluded from study statistics.
    if (this.clock.mode === 'break') { return; }
    // Reuse the existing integer-minute schema. Paused time is excluded.
    const minutes: number = Math.floor(this.clock.elapsedSeconds(this.clock.endAt) / 60);
    this.pendingRecord = new FocusSession(this.sessionId, this.clock.taskId, this.clock.taskTitle,
      this.clock.startAt, this.clock.endAt, minutes, this.clock.natural);
    this.savePending();
  }

  retrySave(): void {
    if (this.persistence === 'failed') { this.savePending(); }
  }

  private savePending(): void {
    const record = this.pendingRecord;
    if (record === null || this.persistence === 'saving') { return; }
    this.persistence = 'saving';
    FocusRepository.save(record).then(() => {
      this.pendingRecord = null;
      this.persistence = 'saved';
      this.revision += 1;
    }).catch(() => {
      this.persistence = 'failed';
    });
  }
}

export const focusTimer: FocusTimerService = new FocusTimerService();
