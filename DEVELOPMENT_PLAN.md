# 开发计划 - 聊天应用（MVP V1.0）

> 前端：Flutter | 后端：Supabase | 版本：V1.0 MVP | 预计周期：3-4 个月

---

## 一、技术选型

| 层级 | 技术 | 说明 |
|------|------|------|
| 前端框架 | Flutter 3.x | 跨平台，一套代码覆盖 Android / iOS |
| 状态管理 | Riverpod | 编译期安全，适合中大型项目 |
| 路由 | GoRouter | 声明式路由，支持深链接 |
| 后端即服务 | Supabase | Auth / PostgreSQL / Storage / Realtime 一体化 |
| 实时通信 | Supabase Realtime | 基于 PostgreSQL Replication 的实时订阅 |
| 文件存储 | Supabase Storage | 头像、图片消息、自定义表情存储 |
| 本地缓存 | SharedPreferences + Drift | 离线消息与用户信息本地持久化 |
| 国际化 | flutter_localizations | 预留多语言支持 |

---

## 二、Supabase 数据库设计

### 2.1 表结构

#### `profiles` — 用户资料

| 列名 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, REFERENCES auth.users(id) | 用户 ID，与 Supabase Auth 关联 |
| email | TEXT | NOT NULL | 邮箱（冗余存储，方便查询） |
| nickname | TEXT | NOT NULL, CHECK(length 2-20) | 昵称 |
| avatar_url | TEXT | | 头像 URL（Supabase Storage 路径） |
| created_at | TIMESTAMPTZ | DEFAULT now() | 创建时间 |
| updated_at | TIMESTAMPTZ | DEFAULT now() | 更新时间 |

#### `friendships` — 好友关系

| 列名 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 记录 ID |
| user_id | UUID | FK → profiles(id), NOT NULL | 发起方 |
| friend_id | UUID | FK → profiles(id), NOT NULL | 接收方 |
| status | TEXT | NOT NULL, CHECK IN ('pending','accepted','rejected') | 状态 |
| created_at | TIMESTAMPTZ | DEFAULT now() | 申请时间 |
| updated_at | TIMESTAMPTZ | DEFAULT now() | 更新时间 |

> 索引：`(user_id, friend_id) UNIQUE WHERE status = 'accepted'`；`(friend_id, status)` 加速查询收到的申请。

#### `conversations` — 会话

| 列名 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 会话 ID |
| user1_id | UUID | FK → profiles(id), NOT NULL | 较小 UUID 的用户 |
| user2_id | UUID | FK → profiles(id), NOT NULL | 较大 UUID 的用户 |
| created_at | TIMESTAMPTZ | DEFAULT now() | 创建时间 |

> 约束：`user1_id < user2_id`，保证一对一会话唯一。

#### `messages` — 消息

| 列名 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 消息 ID |
| conversation_id | UUID | FK → conversations(id), NOT NULL | 所属会话 |
| sender_id | UUID | FK → profiles(id), NOT NULL | 发送者 |
| content_type | TEXT | NOT NULL, CHECK IN ('text','image','sticker') | 消息类型 |
| content | TEXT | NOT NULL | 消息内容（文字原文 / 图片 URL / 表情 URL） |
| created_at | TIMESTAMPTZ | DEFAULT now() | 发送时间 |

> 索引：`(conversation_id, created_at DESC)` — 分页加载历史消息。

#### `stickers` — 自定义表情

| 列名 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 表情 ID |
| owner_id | UUID | FK → profiles(id), NOT NULL | 所属用户 |
| image_url | TEXT | NOT NULL | 图片 URL |
| source_type | TEXT | NOT NULL, CHECK IN ('uploaded','collected') | 来源：上传 / 收藏 |
| source_message_id | UUID | FK → messages(id), NULLABLE | 收藏来源消息（收藏时填写） |
| created_at | TIMESTAMPTZ | DEFAULT now() | 创建时间 |

> 约束：每用户 `source_type = 'uploaded'` 最多 50 条（通过触发器或应用层校验）。

### 2.2 Storage Buckets

| Bucket | 用途 | 策略 |
|--------|------|------|
| avatars | 用户头像 | 公开读，仅本人可写 |
| chat-images | 聊天图片 | 私有，会话参与者可读写 |
| stickers | 自定义表情 | 公开读，仅本人可写 |

### 2.3 RLS（Row Level Security）策略要点

- `profiles`：所有人可读，仅本人可改
- `friendships`：涉及 user_id 或 friend_id 的行可读写
- `conversations`：参与者可读写
- `messages`：会话参与者可读写
- `stickers`：所有人可读，仅 owner 可写/删

---

## 三、Flutter 项目结构

```
lib/
├── main.dart                    # 入口，初始化 Supabase、Riverpod
├── app.dart                     # MaterialApp + GoRouter 配置
│
├── core/                        # 基础设施层
│   ├── constants/               # 常量（Supabase URL/Key 等）
│   ├── theme/                   # 主题定义（颜色、字体、组件样式）
│   ├── utils/                   # 工具函数（日期格式化、校验等）
│   └── extensions/              # Dart 扩展方法
│
├── data/                        # 数据层
│   ├── services/
│   │   ├── auth_service.dart    # Supabase Auth 封装
│   │   ├── profile_service.dart # 用户资料 CRUD
│   │   ├── friend_service.dart  # 好友关系 CRUD
│   │   ├── chat_service.dart    # 消息收发 + Realtime 订阅
│   │   ├── sticker_service.dart # 表情管理
│   │   └── storage_service.dart # 文件上传封装
│   └── local/
│       └── local_cache.dart     # 本地持久化（离线消息等）
│
├── domain/                      # 领域层（可选，MVP 可简化）
│   └── models/
│       ├── user_profile.dart
│       ├── friendship.dart
│       ├── conversation.dart
│       ├── message.dart
│       └── sticker.dart
│
├── features/                    # 功能模块层（按业务划分）
│   ├── auth/                    # 注册 / 登录 / 找回密码
│   │   ├── presentation/
│   │   │   ├── login_page.dart
│   │   │   ├── register_page.dart
│   │   │   ├── forgot_password_page.dart
│   │   │   └── widgets/        # 页面级私有组件
│   │   └── providers/           # Riverpod providers
│   │
│   ├── contacts/                # 好友系统
│   │   ├── presentation/
│   │   │   ├── contacts_page.dart        # 好友列表
│   │   │   ├── search_user_page.dart     # 搜索用户
│   │   │   ├── friend_requests_page.dart # 好友申请管理
│   │   │   ├── user_profile_page.dart    # 用户资料详情
│   │   │   └── widgets/
│   │   └── providers/
│   │
│   ├── chat/                    # 聊天
│   │   ├── presentation/
│   │   │   ├── chat_list_page.dart       # 会话列表（首页 Tab）
│   │   │   ├── chat_page.dart            # 聊天界面
│   │   │   ├── image_preview_page.dart   # 图片预览
│   │   │   └── widgets/
│   │   │       ├── message_bubble.dart
│   │   │       ├── chat_input.dart
│   │   │       └── sticker_picker.dart
│   │   └── providers/
│   │
│   ├── stickers/                # 表情系统
│   │   ├── presentation/
│   │   │   └── sticker_manage_page.dart
│   │   └── providers/
│   │
│   └── profile/                 # 个人中心
│       ├── presentation/
│       │   ├── profile_page.dart
│       │   └── edit_profile_page.dart
│       └── providers/
│
└── shared/                      # 共享 UI 组件
    └── widgets/
        ├── loading_indicator.dart
        ├── avatar_widget.dart
        └── empty_state_widget.dart
```

---

## 四、阶段规划与里程碑

### 阶段 0：项目基础搭建（1 周）

| 任务 | 说明 |
|------|------|
| 创建 Supabase 项目 | 在 Supabase Console 创建项目，获取 URL 和 Anon Key |
| 建库建表 | 执行第 2 节的 SQL，开启 RLS |
| 配置 Storage Buckets | 创建 avatars / chat-images / stickers 三个 bucket 并设置策略 |
| Flutter 项目初始化 | 添加依赖：`supabase_flutter`、`flutter_riverpod`、`go_router`、`image_picker`、`cached_network_image`、`shared_preferences`、`drift` 等 |
| 配置主题 | 定义颜色、字体、组件默认样式 |
| 搭建项目骨架 | 按第 3 节结构创建目录和占位文件 |
| 配置 Supabase Auth | 开启邮箱注册，配置邮件模板 |

**交付物**：可运行的空壳 App + Supabase 基础设施就绪

---

### 阶段 1：用户系统（2 周）

| # | 任务 | 前端 (Flutter) | 后端 (Supabase) |
|---|------|----------------|-----------------|
| 1.1 | 邮箱注册 | 注册页面（邮箱 + 密码表单，输入校验） | Supabase Auth 默认支持；注册成功后通过 DB Trigger 自动创建 `profiles` 行 |
| 1.2 | 邮箱验证 | 验证提示页 / 深链接跳转 | 配置确认邮件模板及 redirect URL |
| 1.3 | 邮箱登录 | 登录页面（邮箱 + 密码） | Supabase Auth `signInWithPassword` |
| 1.4 | 记住登录 & 自动登录 | 本地持久化 session | Supabase Flutter SDK 自动管理 session |
| 1.5 | 密码找回 | 找回密码页面 | Supabase Auth `resetPasswordForEmail` |
| 1.6 | 设置昵称 | EditProfilePage 昵称字段 | `profiles` 表 UPDATE |
| 1.7 | 设置头像 | 图片选择 → 上传 → 更新 avatar_url | Storage 上传 → 更新 `profiles.avatar_url` |
| 1.8 | Auth 状态监听 | Riverpod provider 监听 onAuthStateChange，驱动路由跳转 | — |

**交付物**：完整的注册 → 验证 → 登录 → 设置资料的闭环

---

### 阶段 2：好友系统（1.5 周）

| # | 任务 | 前端 (Flutter) | 后端 (Supabase) |
|---|------|----------------|-----------------|
| 2.1 | 搜索用户 | SearchUserPage：输入邮箱，展示搜索结果 | RPC 函数：`search_by_email(email)` 返回 profile |
| 2.2 | 发送好友申请 | "添加好友"按钮 → 调接口 | INSERT `friendships` (status='pending') |
| 2.3 | 收到的申请列表 | FriendRequestsPage（收到 tab） | SELECT WHERE friend_id = me AND status = 'pending' |
| 2.4 | 发出的申请列表 | FriendRequestsPage（发出 tab） | SELECT WHERE user_id = me AND status = 'pending' |
| 2.5 | 同意/拒绝申请 | 同意/拒绝按钮 | UPDATE `friendships` SET status |
| 2.6 | 撤回申请 | 撤回按钮（发出 tab） | DELETE `friendships` |
| 2.7 | 好友列表 | ContactsPage：展示所有 status='accepted' 的好友 | 查询 friendships + JOIN profiles |
| 2.8 | 删除好友 | 好友详情页删除按钮 | DELETE `friendships` |
| 2.9 | 好友申请实时通知 | Realtime 订阅 friendships 表变更 | 开启 Realtime for `friendships` |

**交付物**：完整的好友搜索 → 申请 → 审批 → 列表管理

---

### 阶段 3：消息系统（2.5 周）

| # | 任务 | 前端 (Flutter) | 后端 (Supabase) |
|---|------|----------------|-----------------|
| 3.1 | 会话创建 | 从好友列表点击"发消息" | RPC：`get_or_create_conversation(friend_id)` |
| 3.2 | 会话列表 | ChatListPage：展示所有会话，最后一条消息摘要 | RPC：查询 conversations + 最新 message |
| 3.3 | 文字消息发送 | ChatInput 输入框 + 发送按钮 | INSERT `messages` (content_type='text') |
| 3.4 | 图片消息发送 | 图片选择 → 预览确认 → 上传 → 发送 | Storage 上传 → INSERT `messages` (content_type='image') |
| 3.5 | 消息实时接收 | Realtime 订阅当前会话的 messages 表 | 开启 Realtime for `messages` |
| 3.6 | 消息气泡 UI | MessageBubble（区分发送/接收，文字/图片/表情） | — |
| 3.7 | 历史消息加载 | 进入聊天加载最近 N 条，上滑加载更多 | SELECT + 分页 (LIMIT/OFFSET) |
| 3.8 | 离线消息缓存 | 本地 SQLite 缓存消息，离线可查看 | — |
| 3.9 | 上线同步 | 检测网络恢复后拉取离线期间新消息 | — |
| 3.10 | 图片预览 | 全屏预览，支持缩放 | — |
| 3.11 | 发送状态显示 | 发送中 / 已发送 / 发送失败 | 应用层状态管理（乐观更新 + 补偿） |

**交付物**：完整的一对一聊天功能，支持文字和图片

---

### 阶段 4：表情系统（1.5 周）

| # | 任务 | 前端 (Flutter) | 后端 (Supabase) |
|---|------|----------------|-----------------|
| 4.1 | 上传自定义表情 | StickerManagePage 上传按钮 → 图片选择 → 上传 | Storage 上传 → INSERT `stickers` (source_type='uploaded') |
| 4.2 | 上传数量限制（50） | 上传前检查数量，超限提示 | RLS 或 RPC 校验 |
| 4.3 | 收藏他人表情 | 聊天气泡长按菜单"收藏" | Storage 复制 / INSERT `stickers` (source_type='collected') |
| 4.4 | 表情选择器 | StickerPicker 组件，展示用户表情库 | SELECT `stickers` WHERE owner_id = me |
| 4.5 | 表情消息发送 | 选择表情 → 发送 | INSERT `messages` (content_type='sticker') |
| 4.6 | 表情管理 | StickerManagePage：查看/删除已上传和收藏的表情 | DELETE `stickers` |
| 4.7 | 表情消息气泡 | 表情类型气泡展示（大图渲染） | — |

**交付物**：完整的自定义表情上传、收藏、使用、管理功能

---

### 阶段 5：个人中心 & 设置（1 周）

| # | 任务 | 前端 (Flutter) | 后端 (Supabase) |
|---|------|----------------|-----------------|
| 5.1 | 个人中心页 | ProfilePage：头像、昵称、菜单入口 | SELECT `profiles` WHERE id = me |
| 5.2 | 编辑资料 | EditProfilePage：修改头像/昵称 | UPDATE `profiles`；Storage 上传 |
| 5.3 | 退出登录 | 确认弹窗 → 清除本地缓存 → 跳转登录 | `supabase.auth.signOut()` |
| 5.4 | 底部导航 | TabBar：会话 / 好友 / 个人中心 | — |

**交付物**：完整的个人中心与导航

---

### 阶段 6：优化 & 测试（1.5 周）

| # | 任务 | 说明 |
|---|------|------|
| 6.1 | 性能优化 | 图片缓存策略、列表懒加载、消息列表虚拟滚动 |
| 6.2 | 离线体验 | 网络断开提示、离线浏览历史消息 |
| 6.3 | 错误处理 | 全局异常捕获、友好错误提示、重试机制 |
| 6.4 | UI 打磨 | 动画过渡、加载骨架屏、空状态设计 |
| 6.5 | 安全加固 | RLS 策略全面测试、输入校验、图片大小/类型限制 |
| 6.6 | 集成测试 | 核心流程端到端测试 |
| 6.7 | 真机测试 | Android / iOS 真机适配与测试 |

**交付物**：可发布的 MVP 版本

---

## 五、依赖清单（pubspec.yaml 核心）

```yaml
dependencies:
  flutter:
    sdk: flutter
  supabase_flutter: ^2.0.0        # Supabase SDK
  flutter_riverpod: ^2.5.0        # 状态管理
  go_router: ^14.0.0              # 路由
  image_picker: ^1.0.0            # 图片选择
  cached_network_image: ^3.3.0    # 图片缓存
  shared_preferences: ^2.2.0      # 轻量 KV 存储
  drift: ^2.15.0                  # 本地 SQLite ORM
  sqlite3_flutter_libs: ^0.5.0    # SQLite
  path_provider: ^2.1.0           # 文件路径
  timeago: ^3.6.0                 # 时间格式化
  flutter_hooks: ^0.20.0          # 简化 Widget 逻辑（可选）
  hooks_riverpod: ^2.5.0          # Riverpod + Hooks（可选）

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  drift_dev: ^2.15.0              # Drift 代码生成
  build_runner: ^2.4.0            # 代码生成工具
```

---

## 六、Supabase 后端关键配置

### 6.1 Auth 配置

- 开启 Email 认证
- 关闭匿名登录
- 设置确认邮件重定向 URL：`io.yourapp://auth-callback`
- 配置邮件模板（注册确认、密码重置）

### 6.2 数据库触发器（示例）

```sql
-- 注册后自动创建 profile
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, nickname)
  VALUES (NEW.id, NEW.email, '用户' || substr(NEW.id::text, 1, 6));
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
```

### 6.3 RPC 函数（示例）

```sql
-- 搜索用户（邮箱精确匹配）
CREATE OR REPLACE FUNCTION public.search_by_email(search_email TEXT)
RETURNS SETOF public.profiles AS $$
  SELECT * FROM public.profiles
  WHERE email = search_email;
$$ LANGUAGE sql STABLE SECURITY DEFINER;

-- 获取或创建会话
CREATE OR REPLACE FUNCTION public.get_or_create_conversation(friend_uuid UUID)
RETURNS UUID AS $$
DECLARE
  conv_id UUID;
  me UUID := auth.uid();
  smaller UUID;
  larger UUID;
BEGIN
  smaller := LEAST(me, friend_uuid);
  larger := GREATEST(me, friend_uuid);

  SELECT id INTO conv_id
  FROM public.conversations
  WHERE user1_id = smaller AND user2_id = larger;

  IF conv_id IS NULL THEN
    INSERT INTO public.conversations (user1_id, user2_id)
    VALUES (smaller, larger)
    RETURNING id INTO conv_id;
  END IF;

  RETURN conv_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
```

---

## 七、关键技术方案

### 7.1 实时消息方案

```
[发送方 Flutter] → INSERT messages → [Supabase PostgreSQL]
                                              │
                                    Realtime (postgres_changes)
                                              │
                                              ▼
[接收方 Flutter] ← onInsert 回调 ← [Supabase Realtime WebSocket]
```

- 使用 `supabase.realtime` 订阅 `postgres_changes`，监听 `messages` 表的 INSERT 事件
- 根据当前打开的会话决定是否展示消息或仅更新未读计数
- 应用层实现心跳和重连机制

### 7.2 离线消息方案

```
上线 → 拉取 last_sync_time 之后的 messages → 写入本地 SQLite
     → 订阅 Realtime 实时推送
离线 → 读取本地 SQLite 展示历史消息
```

- 本地 Drift 数据库缓存消息
- `SharedPreferences` 记录 `last_sync_timestamp`
- 上线后根据时间戳增量同步

### 7.3 图片消息流程

```
选择图片 → 压缩/校验 → 上传至 Supabase Storage (chat-images/)
         → 获取公开/签名 URL → INSERT messages (content_type='image', content=url)
```

### 7.4 表情收藏流程

```
长按表情消息 → 弹出"收藏"选项
            → 复制图片到 stickers bucket (owner_id 目录下)
            → INSERT stickers (source_type='collected', source_message_id=...)
```

---

## 八、里程碑时间线

```
Week 1       │ 阶段 0：基础搭建
Week 2-3     │ 阶段 1：用户系统
Week 4-5     │ 阶段 2：好友系统
Week 5-7.5   │ 阶段 3：消息系统（与阶段2有0.5周重叠）
Week 7.5-9   │ 阶段 4：表情系统
Week 9-10    │ 阶段 5：个人中心
Week 10-11.5 │ 阶段 6：优化与测试
```

> 总计约 **12 周（3 个月）**，留 1-2 周缓冲应对不确定性，符合 PRD 中 3-4 个月的预期。

---

## 九、风险与注意事项

| 风险 | 影响 | 应对 |
|------|------|------|
| Supabase Realtime 连接不稳定 | 消息延迟或丢失 | 实现轮询兜底 + 断线重连 + 本地消息队列 |
| 图片上传大文件导致体验差 | 发送缓慢 | 客户端压缩图片，限制单张 5MB |
| RLS 策略遗漏导致数据泄露 | 安全事故 | 每个阶段结束后做一次 RLS 审查 |
| 离线消息同步冲突 | 消息重复或丢失 | 以服务端 created_at 为准，客户端去重 |
| Supabase 免费额度不足 | 服务中断 | 监控用量，及时升级 Pro 计划 |

---

## 十、验收标准（对齐 PRD）

| 用户故事 | 验收项 |
|---------|--------|
| 注册登录 | 邮箱注册 3 步完成；邮箱验证通过；支持自动登录 |
| 个人资料 | 可从相册选头像；可改昵称；修改后实时更新 |
| 添加好友 | 邮箱精确搜索；可查看资料；申请有反馈 |
| 一对一聊天 | 支持文字和图片；消息实时送达；可查看历史消息 |
| 自定义表情 | 可上传自定义表情；可收藏他人表情；管理方便 |
