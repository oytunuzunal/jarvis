import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { randomUUID } from 'node:crypto';

const file = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', 'data', 'personal-tasks.json');
interface Task { id: string; title: string; due: string | null; created: string; completed: boolean }
function read(): Task[] {
  try {
    const data: unknown = JSON.parse(fs.readFileSync(file, 'utf8'));
    if (!Array.isArray(data)) throw new Error('Invalid task storage');
    return data as Task[];
  } catch (e) {
    if ((e as NodeJS.ErrnoException).code === 'ENOENT') return [];
    throw e;
  }
}
function save(tasks: Task[]) {
  fs.mkdirSync(path.dirname(file), { recursive: true });
  const temp = file + '.' + randomUUID() + '.tmp';
  fs.writeFileSync(temp, JSON.stringify(tasks, null, 2), { mode: 0o600 });
  fs.renameSync(temp, file);
}
export function personalTasks(args: { action?: unknown; title?: unknown; due?: unknown; id?: unknown }) {
  const tasks = read();
  if (args.action === 'list') return { tasks: tasks.filter(t => !t.completed) };
  if (args.action === 'add') {
    const title = typeof args.title === 'string' ? args.title.trim().slice(0, 500) : '';
    if (!title) return { error: 'Görev başlığı gerekli.' };
    const due = typeof args.due === 'string' ? args.due : null;
    if (due && (!/^\d{4}-\d{2}-\d{2}$/.test(due) || !Number.isFinite(Date.parse(due)) || new Date(due).toISOString().slice(0,10) !== due)) return { error: 'Tarih YYYY-MM-DD biçiminde olmalı.' };
    const task: Task = { id: randomUUID(), title, due, created: new Date().toISOString(), completed: false };
    save([...tasks, task]);
    return { task };
  }
  if (args.action === 'complete') {
    const task = tasks.find(t => t.id === args.id);
    if (!task) return { error: 'Görev bulunamadı.' };
    task.completed = true;
    save(tasks);
    return { task };
  }
  return { error: 'Geçersiz işlem.' };
}
