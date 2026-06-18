import { fileIo as fs } from '@kit.CoreFileKit';
import { common } from '@kit.AbilityKit';
import { buffer } from '@kit.ArkTS';
import { BusinessError } from '@kit.BasicServicesKit';

// 用户信息接口
export interface UserInfo {
  username: string;
  password: string;
  nickname: string;
  avatar: string;
  createTime: string;
}

// 用户列表数据
export interface UserListData {
  users: UserInfo[];
}

// 获取文件目录 - 改为普通函数
function getFilesDir(context: common.UIAbilityContext): string {
  return context.filesDir;
}

// 格式化文件路径 - 改为普通函数
function formatUserFilePath(context: common.UIAbilityContext, fileName: string): string {
  return `${getFilesDir(context)}/${fileName}.json`
}

// 保存当前登录用户
export async function saveCurrentUser(user: UserInfo): Promise<void> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let filePath: string = formatUserFilePath(context, 'currentUser');
  let file = fs.openSync(filePath, fs.OpenMode.WRITE_ONLY | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
  fs.writeSync(file.fd, JSON.stringify(user));
  fs.closeSync(file.fd);
}

// 获取当前登录用户
export async function getCurrentUser(): Promise<UserInfo | null> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let filePath: string = formatUserFilePath(context, 'currentUser');
  let accessSync = await fs.access(filePath);
  if (accessSync) {
    let file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);
    let stas = fs.statSync(filePath);
    let readBuffer = new ArrayBuffer(stas.size);
    fs.readSync(file.fd, readBuffer);
    fs.closeSync(file.fd);
    let buf = buffer.from(readBuffer, 0, stas.size);
    return JSON.parse(buf.toString()) as UserInfo;
  }
  return null;
}

// 清除当前登录用户
export async function clearCurrentUser(): Promise<void> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let filePath: string = formatUserFilePath(context, 'currentUser');
  try {
    fs.unlink(filePath);
  } catch (e) {
    // ignore
  }
}

// 保存所有用户列表
export async function saveUserList(userList: UserListData): Promise<void> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let filePath: string = formatUserFilePath(context, 'userList');
  let file = fs.openSync(filePath, fs.OpenMode.WRITE_ONLY | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
  fs.writeSync(file.fd, JSON.stringify(userList));
  fs.closeSync(file.fd);
}

// 获取所有用户列表
export async function getUserList(): Promise<UserListData> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let filePath: string = formatUserFilePath(context, 'userList');
  let accessSync = await fs.access(filePath);
  if (accessSync) {
    let file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);
    let stas = fs.statSync(filePath);
    let readBuffer = new ArrayBuffer(stas.size);
    fs.readSync(file.fd, readBuffer);
    fs.closeSync(file.fd);
    let buf = buffer.from(readBuffer, 0, stas.size);
    return JSON.parse(buf.toString()) as UserListData;
  }
  return { users: [] };
}

// 注册新用户
export async function registerUser(username: string, password: string, nickname: string): Promise<UserInfo> {
  let userList = await getUserList();
  // 检查用户名是否已存在
  let exists = userList.users.some((u: UserInfo) => u.username === username);
  if (exists) {
    throw new Error('用户名已存在');
  }
  let newUser: UserInfo = {
    username: username,
    password: password,
    nickname: nickname || username,
    avatar: '',
    createTime: new Date().toISOString()
  };
  userList.users.push(newUser);
  await saveUserList(userList);
  await saveCurrentUser(newUser);
  return newUser;
}

// 用户登录
export async function loginUser(username: string, password: string): Promise<UserInfo> {
  let userList = await getUserList();
  let user = userList.users.find((u: UserInfo) => u.username === username && u.password === password);
  if (user) {
    await saveCurrentUser(user);
    return user;
  }
  throw new Error('用户名或密码错误');
}

// 退出登录
export async function logoutUser(): Promise<void> {
  await clearCurrentUser();
}

// 检查是否已登录
export async function isLoggedIn(): Promise<boolean> {
  let user = await getCurrentUser();
  return user !== null;
}
