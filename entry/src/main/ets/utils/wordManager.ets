import { fileIo as fs } from '@kit.CoreFileKit';
import { common } from '@kit.AbilityKit';
import { buffer } from '@kit.ArkTS';

// 单词接口
export interface Word {
  id: string;
  word: string;
  phonetic: string;
  meaning: string;
  example: string;
  category: string;
  mastered: boolean;
  reviewCount: number;
  lastReviewTime: string;
  createTime: string;
}

// 学习记录接口
export interface WordRecord {
  id: string;
  wordId: string;
  date: string;
  result: ReviewResult;
  createTime: string;
}

// 复习结果枚举
export enum ReviewResult {
  REMEMBER = 'remember',
  FORGOT = 'forgot'
}

// 单词统计数据接口
export interface WordStats {
  total: number;
  mastered: number;
  learning: number;
}

// 获取文件目录
function getFilesDir(context: common.UIAbilityContext): string {
  return context.filesDir;
}

// 格式化文件路径
function formatFilePath(context: common.UIAbilityContext, fileName: string): string {
  return `${getFilesDir(context)}/${fileName}.json`
}

// 预置单词列表
const PRESET_WORDS: Word[] = [
  { id: '1', word: 'abandon', phonetic: '/əˈbændən/', meaning: 'vt. 放弃；遗弃 n. 放任', example: 'Never abandon your dreams.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '2', word: 'ability', phonetic: '/əˈbɪləti/', meaning: 'n. 能力；才能', example: 'He has the ability to solve problems.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '3', word: 'able', phonetic: '/ˈeɪbl/', meaning: 'adj. 能...的；有能力的', example: 'She is able to speak three languages.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '4', word: 'about', phonetic: '/əˈbaʊt/', meaning: 'prep. 关于；大约 adv. 大约', example: 'What is the book about?', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '5', word: 'above', phonetic: '/əˈbʌv/', meaning: 'prep. 在...上面 adj. 上面的', example: 'The birds fly above the clouds.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '6', word: 'abroad', phonetic: '/əˈbrɔːd/', meaning: 'adv. 在国外；到国外', example: 'He studied abroad for two years.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '7', word: 'absence', phonetic: '/ˈæbsəns/', meaning: 'n. 缺席；缺乏', example: 'His absence was noticed.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '8', word: 'absolute', phonetic: '/ˈæbsəluːt/', meaning: 'adj. 绝对的；完全的', example: 'It is an absolute necessity.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '9', word: 'absorb', phonetic: '/əbˈzɔːrb/', meaning: 'vt. 吸收；理解', example: 'Plants absorb water.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '10', word: 'abstract', phonetic: '/ˈæbstrækt/', meaning: 'adj. 抽象的 n. 摘要', example: 'The concept is too abstract.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '11', word: 'abundant', phonetic: '/əˈbʌndənt/', meaning: 'adj. 丰富的；充裕的', example: 'China has abundant resources.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '12', word: 'academic', phonetic: '/ˌækəˈdemɪk/', meaning: 'adj. 学术的；学院的', example: 'He has good academic achievements.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '13', word: 'accelerate', phonetic: '/əkˈseləreɪt/', meaning: 'v. 加速；加快', example: 'The car accelerated.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '14', word: 'accept', phonetic: '/əkˈsept/', meaning: 'vt. 接受；认可', example: 'Please accept my apology.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '15', word: 'access', phonetic: '/ˈækses/', meaning: 'n. 进入；通道 vt. 访问', example: 'You can access the Internet.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '16', word: 'accident', phonetic: '/ˈæksɪdənt/', meaning: 'n. 事故；意外', example: 'Traffic accidents happen every day.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '17', word: 'accompany', phonetic: '/əˈkʌmpəni/', meaning: 'vt. 陪伴；伴奏', example: 'She accompanied her friend.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '18', word: 'accomplish', phonetic: '/əˈkʌmplɪʃ/', meaning: 'vt. 完成；达到', example: 'We accomplished our goal.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '19', word: 'according', phonetic: '/əˈkɔːrdɪŋ/', meaning: 'adj. 相符的；按照', example: 'According to the news.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '20', word: 'account', phonetic: '/əˈkaʊnt/', meaning: 'n. 账户；描述 vi. 说明', example: 'Open a bank account.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '21', word: 'accumulate', phonetic: '/əˈkjuːmjəleɪt/', meaning: 'v. 积累；堆积', example: 'He accumulated wealth.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '22', word: 'accurate', phonetic: '/ˈækjərət/', meaning: 'adj. 准确的；精确的', example: 'The clock is accurate.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '23', word: 'achieve', phonetic: '/əˈtʃiːv/', meaning: 'vt. 实现；达到', example: 'Achieve your dreams.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '24', word: 'acknowledge', phonetic: '/əkˈnɒlɪdʒ/', meaning: 'vt. 承认；感谢', example: 'I acknowledge my mistake.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '25', word: 'acquire', phonetic: '/əˈkwaɪər/', meaning: 'vt. 获得；学到', example: 'Acquire knowledge.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '26', word: 'adapt', phonetic: '/əˈdæpt/', meaning: 'vt. 使适应；改编', example: 'Adapt to new environment.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '27', word: 'adequate', phonetic: '/ˈædɪkwət/', meaning: 'adj. 足够的；适当的', example: 'Adequate preparation is important.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '28', word: 'adjust', phonetic: '/əˈdʒʌst/', meaning: 'v. 调整；适应', example: 'Adjust the camera.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '29', word: 'admire', phonetic: '/ədˈmaɪər/', meaning: 'vt. 钦佩；欣赏', example: 'I admire his courage.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' },
  { id: '30', word: 'admit', phonetic: '/ədˈmɪt/', meaning: 'vt. 承认；准许进入', example: 'Admit your mistakes.', category: '考研核心词', mastered: false, reviewCount: 0, lastReviewTime: '', createTime: '' }
];

// 保存单词列表
export async function saveWords(context: common.UIAbilityContext, words: Word[]): Promise<void> {
  let filePath: string = formatFilePath(context, 'words');
  let file = fs.openSync(filePath, fs.OpenMode.WRITE_ONLY | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
  fs.writeSync(file.fd, JSON.stringify(words));
  fs.closeSync(file.fd);
}

// 获取单词列表
export async function getWords(): Promise<Word[]> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let filePath: string = formatFilePath(context, 'words');
  let accessSync = await fs.access(filePath);
  if (accessSync) {
    let file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);
    let stas = fs.statSync(filePath);
    let readBuffer = new ArrayBuffer(stas.size);
    fs.readSync(file.fd, readBuffer);
    fs.closeSync(file.fd);
    let buf = buffer.from(readBuffer, 0, stas.size);
    return JSON.parse(buf.toString()) as Word[];
  }
  // 返回预置单词
  let now: string = new Date().toISOString();
  let presetWords: Word[] = PRESET_WORDS.map((w: Word) => {
    let newWord: Word = {
      id: w.id,
      word: w.word,
      phonetic: w.phonetic,
      meaning: w.meaning,
      example: w.example,
      category: w.category,
      mastered: false,
      reviewCount: 0,
      lastReviewTime: '',
      createTime: now
    };
    return newWord;
  });
  await saveWords(context, presetWords);
  return presetWords;
}

// 获取未掌握的单词
export async function getUnmasteredWords(): Promise<Word[]> {
  let words: Word[] = await getWords();
  return words.filter((w: Word) => !w.mastered);
}

// 标记单词为已掌握
export async function markWordMastered(wordId: string, mastered: boolean): Promise<void> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let words: Word[] = await getWords();
  let index: number = words.findIndex((w: Word) => w.id === wordId);
  if (index !== -1) {
    words[index].mastered = mastered;
    words[index].lastReviewTime = new Date().toISOString();
    await saveWords(context, words);
  }
}

// 更新单词复习记录
export async function updateWordReview(wordId: string, result: ReviewResult): Promise<void> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let words: Word[] = await getWords();
  let index: number = words.findIndex((w: Word) => w.id === wordId);
  if (index !== -1) {
    words[index].reviewCount += 1;
    words[index].lastReviewTime = new Date().toISOString();
    if (result === ReviewResult.REMEMBER && words[index].reviewCount >= 3) {
      words[index].mastered = true;
    }
    await saveWords(context, words);
  }
}

// 获取学习统计
export async function getWordStats(): Promise<WordStats> {
  let words: Word[] = await getWords();
  let total: number = words.length;
  let masteredCount: number = 0;
  for (let i = 0; i < words.length; i++) {
    if (words[i].mastered) {
      masteredCount++;
    }
  }
  return { total: total, mastered: masteredCount, learning: total - masteredCount };
}

// 保存单词学习记录
export async function saveWordRecords(context: common.UIAbilityContext, records: WordRecord[]): Promise<void> {
  let filePath: string = formatFilePath(context, 'wordRecords');
  let file = fs.openSync(filePath, fs.OpenMode.WRITE_ONLY | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
  fs.writeSync(file.fd, JSON.stringify(records));
  fs.closeSync(file.fd);
}

// 获取单词学习记录
export async function getWordRecords(): Promise<WordRecord[]> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let filePath: string = formatFilePath(context, 'wordRecords');
  let accessSync = await fs.access(filePath);
  if (accessSync) {
    let file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);
    let stas = fs.statSync(filePath);
    let readBuffer = new ArrayBuffer(stas.size);
    fs.readSync(file.fd, readBuffer);
    fs.closeSync(file.fd);
    let buf = buffer.from(readBuffer, 0, stas.size);
    return JSON.parse(buf.toString()) as WordRecord[];
  }
  return [];
}

// 添加单词学习记录
export async function addWordRecord(wordId: string, result: ReviewResult): Promise<void> {
  let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
  let records: WordRecord[] = await getWordRecords();
  let today: string = new Date().toISOString().split('T')[0];
  let newRecord: WordRecord = {
    id: Date.now().toString(),
    wordId: wordId,
    date: today,
    result: result,
    createTime: new Date().toISOString()
  };
  records.push(newRecord);
  await saveWordRecords(context, records);
  await updateWordReview(wordId, result);
}
