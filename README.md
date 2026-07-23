# Postgraduate-English-Assistant

## 项目简介

**Postgraduate-English-Assistant（考研英语助手）** 是一款基于 HarmonyOS 的移动端学习辅助应用，主要面向考研英语备考场景，提供学习计划、单词背诵、考研倒计时、视频学习、音频学习、每日阅读、图片资料查看、英语单词排行和考研英语 AI 客服等功能，帮助用户更系统地安排英语学习任务，提高备考效率。

项目采用前后端分离结构：前端使用 HarmonyOS、ArkTS 和 ArkUI 进行页面开发，结合 HarmonyOS 的路由、资源管理、音视频播放等能力，实现多个学习场景下的移动端交互功能；后端使用 Node.js + Express 提供接口服务，并结合 json-server/JSON 文件作为轻量级数据存储方案，适合课程设计、项目展示和本地开发调试。

## 功能模块

### 用户模块

* 用户注册
* 用户登录
* 昵称信息填写
* 个人中心入口
* 账号相关信息管理

### 考研学习模块

* **学习计划**：用于制定和跟踪学习目标
* **学习计划推进**：支持按目标学习时长自动拆分学习进度，每次推进固定比例，任务完成后自动删除
* **单词背诵**：提供考研核心词汇学习入口，支持自定义添加单词
* **考研倒计时**：展示距离考试的剩余时间
* **视频学习**：支持考研英语相关视频课程学习
* **音频学习**：支持英语听力、词汇音频、精听泛听等音频学习内容
* **每日阅读**：提供英语阅读训练入口
* **图片中心**：展示词汇、语法、阅读技巧、写作模板、真题考点等学习资料图片
* **学习待办**：用于记录每日学习任务
* **英语单词排行**：根据学习分数、单词学习数量等数据展示用户排名
* **AI 客服/学习助手**：接入 DeepSeek AI，对考研英语学习问题进行智能问答

### AI 与排行模块

* **考研英语 AI 客服**：通过后端 `/api/chat` 接口转发 AI 请求，为用户提供考研英语学习答疑
* **学习排行**：通过 `/api/ranking` 获取排行榜数据，通过 `/api/ranking/update` 更新用户学习积分和单词数量
* **收藏与学习记录**：支持难词、长难句、错题等学习资料的收藏、删除和查询
* **用户头像上传**：支持头像文件上传和 Base64 图片上传

### 资料展示模块

图片中心按照不同学习类型进行分类展示，包括：

* 词汇资料
* 语法资料
* 阅读技巧
* 写作模板
* 真题考点
* 翻译技巧
* 长难句解析

### 音视频学习模块

项目中集成了本地音视频资源，可用于播放学习音频和视频课程。音频学习页面支持：

* 音频分类筛选
* 音频播放与暂停
* 音量调节
* 播放状态提示
* 播放器资源释放

视频学习页面可用于展示和播放考研英语相关视频资源。

### 辅助功能

项目中还保留了简单的记账入口和设置页面，可用于记录每日收支、清空缓存和进入个人中心等操作。

## 技术栈

### 前端

* HarmonyOS
* ArkTS
* ArkUI
* DevEco Studio
* Hvigor
* oh-package
* MediaKit
* AudioKit
* AbilityKit
* ArkUI promptAction
* HarmonyOS Router

### 后端

* Node.js
* Express
* json-server
* Axios
* CORS
* Multer
* DeepSeek AI API

### 数据存储

项目后端目前采用轻量级 JSON 文件存储，主要数据保存在 `server/db.json` 中，包括用户信息、AI 聊天记录、收藏数据和排行榜数据。项目中引入了 `json-server`，并在后端挂载了 `/api/db` 作为兼容或调试用的 JSON 数据接口，因此可以理解为当前数据库方案是 **json-server + db.json 文件模拟数据库**，不是 MySQL、MongoDB 这类独立数据库。

## 项目结构

```text
Postgraduate-English-Assistant
├── AppScope
│   ├── app.json5
│   └── resources
│       └── base
│           ├── element
│           └── media
├── entry
│   ├── build-profile.json5
│   ├── hvigorfile.ts
│   ├── oh-package.json5
│   └── src
│       ├── main
│       │   ├── ets
│       │   │   ├── entryability
│       │   │   ├── entrybackupability
│       │   │   ├── pages
│       │   │   │   ├── view
│       │   │   │   │   ├── login
│       │   │   │   │   ├── register
│       │   │   │   │   ├── study
│       │   │   │   │   ├── examTimer
│       │   │   │   │   ├── book
│       │   │   │   │   ├── profile
│       │   │   │   │   └── setting
│       │   │   └── utils
│       │   ├── resources
│       │   │   ├── base
│       │   │   ├── rawfile
│       │   │   ├── zh_CN
│       │   │   └── en_US
│       │   └── module.json5
│       ├── mock
│       ├── ohosTest
│       └── test
├── hvigor
├── server
│   ├── server.js
│   ├── package.json
│   ├── db.json
│   ├── uploads
│   └── audio
├── build-profile.json5
├── hvigorfile.ts
├── oh-package.json5
├── oh-package-lock.json5
└── README.md
```

## 运行环境

建议使用以下环境打开和运行项目：

* DevEco Studio
* HarmonyOS SDK
* ArkTS 开发环境
* ohpm 包管理工具
* Node.js
* npm

如果本地依赖未自动同步，可尝试在项目根目录执行：

```bash
ohpm install
```

后端依赖可在 `server` 目录执行：

```bash
npm install
```

## 运行步骤

1. 克隆项目到本地：

```bash
git clone git@github.com:liu23377777/Postgraduate-English-Assistant.git
```

2. 使用 DevEco Studio 打开项目目录。

3. 启动后端服务：

```bash
cd server
npm install
npm start
```

后端默认运行在：

```text
http://localhost:3000
```

如果需要使用 AI 客服功能，需要配置 `DEEPSEEK_API_KEY` 环境变量；如果不配置，普通学习功能仍可使用，但 AI 对话接口会提示 AI 服务不可用。
可以直接在Postgraduate-English-Assistant\server\start.bat点击启动然后输入apikey即可实现ai客服调用，记得在终端打开npm start

4. 等待前端项目依赖和工程配置同步完成。

5. 选择 `entry` 模块。

6. 启动模拟器或连接 HarmonyOS 真机设备。

7. 点击 DevEco Studio 中的运行按钮，编译并运行项目。

## Git 忽略说明

项目已配置 `.gitignore`，用于忽略本地缓存、依赖目录、编译产物和 IDE 配置等文件，例如：

```text
node_modules
oh_modules
.hvigor
.appanalyzer
build
.idea
local.properties
.env
```

这些文件通常不需要提交到 GitHub，重新打开项目后可由 DevEco Studio 或构建工具自动生成。

## 项目亮点

* 面向考研英语备考场景，功能模块清晰
* 使用 ArkTS 和 ArkUI 构建 HarmonyOS 原生页面
* 使用 Node.js + Express 提供后端接口
* 使用 json-server 与 `db.json` 作为轻量级数据存储方案，便于本地调试和演示
* 支持多页面路由跳转和模块化页面管理
* 集成学习计划、词汇、阅读、音频、视频、图片资料等多种学习方式
* 支持自定义添加单词和学习计划进度推进
* 支持英语单词学习排行，展示用户学习成果
* 接入 DeepSeek AI，实现考研英语 AI 客服问答
* 支持本地资源加载和音频播放控制
* 页面风格简洁，适合移动端学习类应用展示
* 项目结构清晰，便于后续扩展功能模块

## 后续优化方向

* 将当前 JSON 文件存储升级为 MySQL、MongoDB 或云数据库
* 完善真实后端接口，实现用户数据云端同步
* 增加学习打卡和学习统计功能
* 增加词汇复习算法，例如艾宾浩斯记忆曲线
* 增加阅读题库和真题练习模块
* 增加音视频学习进度记录
* 优化图片详情页的缩放和拖动体验
* 补充更多考研英语学习资源
* 增加项目截图和功能演示 GIF

## 项目截图

待补充。

## 说明

本项目主要用于 HarmonyOS 应用开发学习、课程设计或项目展示。项目中的部分音视频和图片资源可根据实际需要进行替换或扩展。

当前项目的前端为 HarmonyOS 原生应用，后端为 Node.js + Express 服务，数据层使用 `server/db.json` 作为 JSON 文件数据库，并通过 json-server 提供部分调试和兼容接口。AI 客服功能通过后端接口调用 DeepSeek AI API 实现。
