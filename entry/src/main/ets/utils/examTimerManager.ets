import { fileIo as fs } from '@kit.CoreFileKit';
import { common } from '@kit.AbilityKit';
import { buffer } from '@kit.ArkTS';

// 考试类型
export enum ExamType {
  GRADUATE = 'graduate',
  CET4 = 'cet4',
  CET6 = 'cet6'
}

// 考试信息接口
export interface ExamInfo {
  examType: ExamType;
  examName: string;
  targetDate: string;
  totalDays: number;
  remainingDays: number;
  lastUpdate: string;
}

// 获取文件目录 - 改为普通函数
function getFilesDir(context: common.UIAbilityContext): string {
  return context.filesDir;
}

// 格式化文件路径 - 改为普通函数
function formatExamFilePath(context: common.UIAbilityContext): string {
  return `${getFilesDir(context)}/examTimer.json`
}

// 保存考试信息
export async function saveExamInfo(examInfo: ExamInfo): Promise<void> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let filePath: string = formatExamFilePath(context);
  let file = fs.openSync(filePath, fs.OpenMode.WRITE_ONLY | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
  fs.writeSync(file.fd, JSON.stringify(examInfo));
  fs.closeSync(file.fd);
}

// 获取考试信息
export async function getExamInfo(): Promise<ExamInfo | null> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let filePath: string = formatExamFilePath(context);
  let accessSync = await fs.access(filePath);
  if (accessSync) {
    let file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);
    let stas = fs.statSync(filePath);
    let readBuffer = new ArrayBuffer(stas.size);
    fs.readSync(file.fd, readBuffer);
    fs.closeSync(file.fd);
    let buf = buffer.from(readBuffer, 0, stas.size);
    return JSON.parse(buf.toString()) as ExamInfo;
  }
  return null;
}

// 计算剩余天数
export function calculateRemainingDays(targetDate: string): number {
  let now = new Date();
  let target = new Date(targetDate);
  let diff = target.getTime() - now.getTime();
  let days = Math.ceil(diff / (1000 * 60 * 60 * 24));
  return days > 0 ? days : 0;
}

// 获取考试名称
export function getExamName(examType: ExamType): string {
  switch (examType) {
    case ExamType.GRADUATE:
      return '考研英语';
    case ExamType.CET4:
      return '大学英语四级';
    case ExamType.CET6:
      return '大学英语六级';
    default:
      return '未知考试';
  }
}

// 获取考试默认日期
export function getDefaultExamDate(examType: ExamType): string {
  let date = new Date();
  switch (examType) {
    case ExamType.GRADUATE:
      date.setMonth(date.getMonth() + 6);
      break;
    case ExamType.CET4:
    case ExamType.CET6:
      date.setMonth((date.getMonth() + 3) % 12);
      if (date.getMonth() < 6) {
        date.setMonth(6);
      } else {
        date.setMonth(0);
        date.setFullYear(date.getFullYear() + 1);
      }
      break;
  }
  let year: string = date.getFullYear().toString();
  let month: string = (date.getMonth() + 1).toString().padStart(2, '0');
  let day: string = date.getDate().toString().padStart(2, '0');
  return `${year}-${month}-${day}`;
}
