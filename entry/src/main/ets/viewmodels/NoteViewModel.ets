import { StudyNote } from '../models/StudyNote';
import { NoteRepository } from '../data/repositories/NoteRepository';

/**
 * 笔记页面 ViewModel：隔离页面与 Repository。
 */
export class NoteViewModel {
  getNotes(): Promise<StudyNote[]> {
    return NoteRepository.getAll();
  }

  createNote(note: StudyNote): Promise<void> {
    return NoteRepository.create(note);
  }

  updateNote(note: StudyNote): Promise<void> {
    return NoteRepository.update(note);
  }

  deleteNote(id: string): Promise<void> {
    return NoteRepository.delete(id);
  }
}
