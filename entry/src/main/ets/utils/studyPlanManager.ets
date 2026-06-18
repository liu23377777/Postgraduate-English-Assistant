import { fileIo as fs } from '@kit.CoreFileKit';
import { common } from '@kit.AbilityKit';
import { buffer } from '@kit.ArkTS';

// 学习计划接口
export interface StudyPlan {
  id: string;
  title: string;
  description: string;
  targetHours: number;
  completedHours: number;
  startDate: string;
  endDate: string;
  status: PlanStatus;
  createTime: string;
}

// 学习计划状态枚举
export enum PlanStatus {
  PENDING = 'pending',
  IN_PROGRESS = 'in_progress',
  COMPLETED = 'completed'
}

// 学习记录接口
export interface StudyRecord {
  id: string;
  planId: string;
  date: string;
  hours: number;
  note: string;
  createTime: string;
}

// 获取文件目录
function getFilesDir(context: common.UIAbilityContext): string {
  return context.filesDir;
}

// 格式化文件路径
function formatFilePath(context: common.UIAbilityContext, fileName: string): string {
  return `${getFilesDir(context)}/${fileName}.json`
}

// 生成UUID
function generateUUID(): string {
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c: string) => {
    let r: number = Math.random() * 16 | 0;
    let v: number = c === 'x' ? r : (r & 0x3 | 0x8);
    return v.toString(16);
  });
}

// 保存学习计划列表
export async function saveStudyPlans(context: common.UIAbilityContext, plans: StudyPlan[]): Promise<void> {
  let filePath: string = formatFilePath(context, 'studyPlans');
  let file = fs.openSync(filePath, fs.OpenMode.WRITE_ONLY | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
  fs.writeSync(file.fd, JSON.stringify(plans));
  fs.closeSync(file.fd);
}

// 获取学习计划列表
export async function getStudyPlans(): Promise<StudyPlan[]> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let filePath: string = formatFilePath(context, 'studyPlans');
  let accessSync = await fs.access(filePath);
  if (accessSync) {
    let file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);
    let stas = fs.statSync(filePath);
    let readBuffer = new ArrayBuffer(stas.size);
    fs.readSync(file.fd, readBuffer);
    fs.closeSync(file.fd);
    let buf = buffer.from(readBuffer, 0, stas.size);
    return JSON.parse(buf.toString()) as StudyPlan[];
  }
  return [];
}

// 添加学习计划
export async function addStudyPlan(title: string, description: string, targetHours: number, startDate: string, endDate: string): Promise<StudyPlan> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let plans: StudyPlan[] = await getStudyPlans();
  let newPlan: StudyPlan = {
    id: generateUUID(),
    title: title,
    description: description,
    targetHours: targetHours,
    completedHours: 0,
    startDate: startDate,
    endDate: endDate,
    status: PlanStatus.PENDING,
    createTime: new Date().toISOString()
  };
  plans.push(newPlan);
  await saveStudyPlans(context, plans);
  return newPlan;
}

// 更新学习计划
export async function updateStudyPlan(context: common.UIAbilityContext, plan: StudyPlan): Promise<void> {
  let plans: StudyPlan[] = await getStudyPlans();
  let index: number = plans.findIndex((p: StudyPlan) => p.id === plan.id);
  if (index !== -1) {
    plans[index] = plan;
    await saveStudyPlans(context, plans);
  }
}

// 删除学习计划
export async function deleteStudyPlan(planId: string): Promise<void> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let plans: StudyPlan[] = await getStudyPlans();
  let filteredPlans: StudyPlan[] = plans.filter((p: StudyPlan) => p.id !== planId);
  await saveStudyPlans(context, filteredPlans);
  // 同时删除相关的学习记录
  await deleteStudyRecordsByPlanId(planId);
}

// 保存学习记录
export async function saveStudyRecords(context: common.UIAbilityContext, records: StudyRecord[]): Promise<void> {
  let filePath: string = formatFilePath(context, 'studyRecords');
  let file = fs.openSync(filePath, fs.OpenMode.WRITE_ONLY | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
  fs.writeSync(file.fd, JSON.stringify(records));
  fs.closeSync(file.fd);
}

// 获取学习记录
export async function getStudyRecords(): Promise<StudyRecord[]> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let filePath: string = formatFilePath(context, 'studyRecords');
  let accessSync = await fs.access(filePath);
  if (accessSync) {
    let file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);
    let stas = fs.statSync(filePath);
    let readBuffer = new ArrayBuffer(stas.size);
    fs.readSync(file.fd, readBuffer);
    fs.closeSync(file.fd);
    let buf = buffer.from(readBuffer, 0, stas.size);
    return JSON.parse(buf.toString()) as StudyRecord[];
  }
  return [];
}

// 添加学习记录
export async function addStudyRecord(planId: string, date: string, hours: number, note: string): Promise<StudyRecord> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let records: StudyRecord[] = await getStudyRecords();
  let newRecord: StudyRecord = {
    id: generateUUID(),
    planId: planId,
    date: date,
    hours: hours,
    note: note,
    createTime: new Date().toISOString()
  };
  records.push(newRecord);

  // 更新计划的完成时间
  let plans: StudyPlan[] = await getStudyPlans();
  let planIndex: number = plans.findIndex((p: StudyPlan) => p.id === planId);
  if (planIndex !== -1) {
    plans[planIndex].completedHours += hours;
    if (plans[planIndex].completedHours >= plans[planIndex].targetHours) {
      plans[planIndex].status = PlanStatus.COMPLETED;
    } else {
      plans[planIndex].status = PlanStatus.IN_PROGRESS;
    }
    await saveStudyPlans(context, plans);
  }

  await saveStudyRecords(context, records);
  return newRecord;
}

// 根据计划ID删除学习记录
export async function deleteStudyRecordsByPlanId(planId: string): Promise<void> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let records: StudyRecord[] = await getStudyRecords();
  let filteredRecords: StudyRecord[] = records.filter((r: StudyRecord) => r.planId !== planId);
  await saveStudyRecords(context, filteredRecords);
}

// 获取今天的学习时长
export async function getTodayStudyHours(): Promise<number> {
  let records: StudyRecord[] = await getStudyRecords();
  let today: string = new Date().toISOString().split('T')[0];
  let todayRecords: StudyRecord[] = records.filter((r: StudyRecord) => r.date === today);
  let totalHours: number = 0;
  for (let i: number = 0; i < todayRecords.length; i++) {
    totalHours += todayRecords[i].hours;
  }
  return totalHours;
}

// 获取本周学习时长
export async function getWeekStudyHours(): Promise<number> {
  let records: StudyRecord[] = await getStudyRecords();
  let now: Date = new Date();
  let weekStart: Date = new Date(now);
  weekStart.setDate(now.getDate() - now.getDay());
  let weekStartStr: string = weekStart.toISOString().split('T')[0];
  let weekRecords: StudyRecord[] = records.filter((r: StudyRecord) => r.date >= weekStartStr);
  let totalHours: number = 0;
  for (let i: number = 0; i < weekRecords.length; i++) {
    totalHours += weekRecords[i].hours;
  }
  return totalHours;
}
