# Demo 测试步骤与待实现清单

## 测试步骤

1. 编辑器打开 `project.godot`，按 F5 运行。大厅应显示昵称、学习/抽卡/消消乐/塔防积分、同步状态 `offline`、5 个玩法入口。
2. 换装：切换五个分类；点击未解锁服装弹「未解锁」提示；点击已解锁服装装备；点「保存造型」弹成功提示；重启确认装备保留。
3. 抽卡：切换普通/限定卡池；点单抽与十连；结果弹窗按 `[N]/[R]/[SR]/[SSR]` 文字展示；核对抽卡积分扣除、重复返还、保底进度、解锁记录；重启确认。
4. 答题：切换一年级上~五年级上（每级 16 题，共 80 题）；题干与公式由内嵌 LaTeX 子集编译显示；提交答案后核对对错反馈、学习积分、错题记录；重启确认。
5. 消消乐：点击相邻两格交换，形成三消后消除、下落填充、连锁计分、扣步数；达标或步数用尽弹结算；点「重新开始」重置。
6. 塔防：选箭塔/冰塔/炮塔后点击地图建造点放置；点击已有塔可升级或出售；点「开始波次」观察敌人移动、塔自动开火、击杀得金币与塔防积分、漏怪扣生命；胜利/失败弹窗。
7. 存档：任意积分变化后查看 `%APPDATA%/Godot/app_userdata/Study Motivation/study_motivation_save.json`，重启游戏验证读取。
8. 打包：用 Godot 导出 "Windows Desktop" 预设，产物为 `export/windows/StudyMotivation.exe`，双击可运行。
9. 云端同步：填好 `data/net/supabase_config.json` 后启动，顶栏同步状态应从 `offline` 变为 `synced`；点顶栏「同步」可手动触发，答一道题会自动上传。到云控制台核对 `Player` / `players` 表中的记录。

## 云端配置（默认 LeanCloud 国际版，免费无卡无谷歌）

1. 打开 leancloud.app（国际版）→ 邮箱注册并验证手机号 → 创建应用，选「开发版」（免费：1 GB 存储、3 万次/天 API）。
2. 控制台 → 设置 → 应用凭证，抄下 **App ID**、**App Key**、**服务器地址**（形如 `https://xxx.api.lncldglobal.com`）。
3. 数据存储 → 创建 Class `Player`，权限设为所有用户可读写（测试用）。
4. 填入 `data/net/supabase_config.json`：

```json
"provider": "leancloud",
"url": "https://xxx.api.lncldglobal.com/1.1",
"app_id": "你的 App ID",
"app_key": "你的 App Key",
"class_name": "Player"
```

留空则自动离线降级，只读本地存档。

## 切换到 Supabase（可选）

把 `provider` 改为 `"supabase"`，填 `url`（`https://<项目>.supabase.co/rest/v1`）与 `anon_key`，并在 SQL Editor 建表：

```sql
create table if not exists public.players (
  player_id text primary key,
  nickname text,
  coins int default 0,
  study_points int default 0,
  gacha_points int default 0,
  match3_points int default 0,
  td_points int default 0,
  unlocked_costumes jsonb default '[]'::jsonb,
  equipped jsonb default '{}'::jsonb,
  gacha_records jsonb default '[]'::jsonb,
  pity_progress jsonb default '{}'::jsonb,
  unlocked_modules jsonb default '[]'::jsonb,
  settings jsonb default '{}'::jsonb,
  updated_at timestamptz default now()
);
alter table public.players enable row level security;
create policy "anon_dev_access" on public.players
  for all to anon using (true) with check (true);
```

两种后端共用 `NetManager` 的 HTTPRequest 与 `SupabaseClient` 的上传确认、冲突字段检测和 `local_first_no_overwrite` 策略：本地有未上传修改时绝不下载覆盖。

## 待实现清单

- **原有业务模块（当前工程不存在，本次未实现）**：QuotaManager、额度面板、兑换提交、OA 申请、充值订单、免答题卡、心跳上报。需先确定服务端接口协议，再补客户端入口并与玩法积分打通；额度扣减、审批、核销仍由服务端校验。
- **Android APK 导出**：工程已配置 720×1280 竖屏、expand 拉伸与 `android/permissions/INTERNET=true`；本机缺 Android 导出模板，安装 4.7.2 Android 模板后可导出。
- **美术与音效资源**：当前为统一基础 UI 与色块/文字占位，`UIStyle.safe_texture()` 已做缺失回落；后续可接入图标、服装立绘与音效。
- **LaTeX 全语法**：当前内嵌子集支持 `\frac`、`\sqrt`、`\text`、上下标与常用符号；矩阵、分段函数等复杂环境待扩展。
- **内容扩充**：题库为古田小学 1~5 年级（上）通用知识点 80 题（教材版本待确认）；塔防、消消乐各 1 关，后续可加关卡与波次配置。
