# 企業級 Git 工作流指南

本文檔記錄了大型科技公司標準的Git操作規範和最佳實踐。

## 目錄

1. [分支管理策略](#1-分支管理策略)
2. [代碼提交規範](#2-代碼提交規範)
3. [版本號與標籤管理](#3-版本號與標籤管理)
4. [代碼修復操作](#4-代碼修復操作)
5. [代碼審查輔助](#5-代碼審查輔助)
6. [衝突解決](#6-衝突解決)
7. [歷史記錄管理](#7-歷史記錄管理)

---

## 1. 分支管理策略

### Git Flow 分支模型

```
main/master ────────────────────────────────■─────────■───────────►
              \                             /         /
develop ──────■──────■──────■──────────────■─────────■─────────────►
              \      \      \                   /
feature/X     ■──────■      \                 /
                             \               /
release/v1.0.0                ■─────────────■
                               \
hotfix/Y                        ■───────────■
```

### 標準分支類型

| 分支類型 | 命名規範 | 用途 | 生命周期 |
|---------|---------|------|---------|
| main/master | - | 生產環境代碼，隨時可發布 | 永久 |
| develop | - | 開發主幹，集成所有功能 | 永久 |
| feature | `feature/功能描述` | 新功能開發 | 短期，合併後刪除 |
| release | `release/vX.Y.Z` | 版本發布預備 | 短期，發布後刪除 |
| hotfix | `hotfix/問題描述` | 生產環境緊急修復 | 短期，修復後刪除 |

### 分支操作命令

#### 創建功能分支
```bash
# 從 develop 創建新功能分支
git checkout develop
git pull origin develop
git checkout -b feature/user-authentication

# 推送到遠程
git push -u origin feature/user-authentication
```

#### 合併功能分支
```bash
# 切換到 develop
git checkout develop
git pull origin develop

# 使用 --no-ff 保留分支歷史
git merge --no-ff feature/user-authentication

# 推送合併結果
git push origin develop

# 刪除本地和遠程分支
git branch -d feature/user-authentication
git push origin --delete feature/user-authentication
```

#### 創建發布分支
```bash
# 從 develop 創建發布分支
git checkout develop
git pull origin develop
git checkout -b release/v1.0.0

# 推送發布分支
git push -u origin release/v1.0.0
```

#### 完成發布分支
```bash
# 合併到 main
git checkout main
git merge --no-ff release/v1.0.0
git tag -a v1.0.0 -m "Release v1.0.0 - 正式發布"

# 合併回 develop
git checkout develop
git merge --no-ff release/v1.0.0

# 推送所有變更
git push origin main
git push origin develop
git push origin v1.0.0

# 刪除發布分支
git branch -d release/v1.0.0
git push origin --delete release/v1.0.0
```

#### 緊急修復分支
```bash
# 從 main 創建熱修復分支
git checkout main
git pull origin main
git checkout -b hotfix/payment-bug-fix

# 修復完成後合併
git checkout main
git merge --no-ff hotfix/payment-bug-fix
git tag -a v1.0.1 -m "Hotfix v1.0.1 - 修復支付問題"

# 合併回 develop
git checkout develop
git merge --no-ff hotfix/payment-bug-fix

# 推送並刪除
git push origin main
git push origin develop
git push origin v1.0.1
git branch -d hotfix/payment-bug-fix
```

---

## 2. 代碼提交規範

### Conventional Commits 規範

```
<type>(<scope>): <subject>
<BLANK LINE>
<body>
<BLANK LINE>
<footer>
```

### Type 類型

| 類型 | 說明 | 示例 |
|-----|------|------|
| feat | 新功能 | `feat(auth): 增加手機驗證登錄` |
| fix | 修復bug | `fix(payment): 修正支付金額計算錯誤` |
| docs | 文檔更新 | `docs(api): 更新訂單接口文檔` |
| style | 代碼風格 | `style: 統一使用4空格縮進` |
| refactor | 重構 | `refactor(user): 重構用戶信息結構` |
| perf | 性能優化 | `perf(search): 優化搜索查詢速度` |
| test | 測試相關 | `test(auth): 添加登錄單元測試` |
| chore | 構建/工具 | `chore: 更新依賴包版本` |
| ci | CI/CD | `ci: 添加自動部署腳本` |
| revert | 回滾 | `revert: 回滾提交 abc1234` |

### 標準提交流程

```bash
# 查看變更狀態
git status

# 交互式添加（推薦）
git add -i

# 或添加特定文件
git add src/auth.js src/payment.js

# 規範化提交
git commit -m "feat(auth): 增加手機驗證登錄功能

- 實現短信驗證碼發送
- 添加登錄日誌記錄
- 處理驗證碼過期邏輯

Closes #123"

# 推送前拉取最新代碼
git pull --rebase origin develop

# 解決衝突後繼續
# git rebase --continue

# 推送代碼
git push origin feature/user-authentication
```

---

## 3. 版本號與標籤管理

### 語義化版本 (Semantic Versioning)

```
v MAJOR . MINOR . PATCH
  |        |        |
  |        |        └─ 向後兼容的bug修復
  |        └─── 向後兼容的功能性新增
  └──────── 不兼容的API修改
```

### 標籤操作

#### 創建附註標籤（推薦）
```bash
# 創建帶註釋的標籤
git tag -a v1.0.0 -m "Release v1.0.0

功能特性：
- 完成用戶認證模塊
- 實現支付系統
- 添加訂單管理功能

Bug修復：
- 修復登錄頁面閃退問題
- 修正價格顯示格式"

# 推送單個標籤
git push origin v1.0.0

# 推送所有標籤
git push origin --tags
```

#### 查看標籤信息
```bash
# 列出所有標籤
git tag -l

# 過濾標籤
git tag -l "v1.*"

# 查看標籤詳情
git show v1.0.0
```

#### 刪除標籤
```bash
# 刪除本地標籤
git tag -d v1.0.0

# 刪除遠程標籤
git push origin --delete v1.0.0
```

---

## 4. 代碼修復操作

### Cherry-Pick 挑選提交

**使用場景：** 將特定提交從一個分支應用到另一個分支，常見於熱修復。

```bash
# 查看提交歷史找到目標commit hash
git log --oneline

# 挑選單個提交
git cherry-pick abc1234

# 挑選多個提交
git cherry-pick abc1234 def5678

# 挑選連續範圍的提交
git cherry-pick abc1234..def5678

# 衝突解決後繼續
git cherry-pick --continue

# 放棄cherry-pick
git cherry-pick --abort
```

**最佳實踐：**
- 儘量在發布分支上修復問題，再cherry-pick回開發分支
- 使用 `-x` 參數記錄原始commit信息
- cherry-pick後驗證代碼功能正確性

### Revert 回滾提交

**使用場景：** 撤銷已提交的代碼，保留歷史記錄。

```bash
# 回滾單個提交
git revert abc1234

# 回滾多個提交
git revert abc1234 def5678

# 回滾合併提交（指定父節點）
git revert -m 1 merge_commit_hash

# 不立即提交，僅修改工作區
git revert -n abc1234
```

**Revert vs Reset 對比：**

| 操作 | 是否修改歷史 | 使用場景 | 安全性 |
|-----|-------------|---------|-------|
| git revert | ❌ 不修改 | 已推送的公共分支 | ✅ 安全 |
| git reset | ✅ 修改歷史 | 僅本地未推送分支 | ⚠️ 危險 |

### Reset 重置（慎用）

```bash
# 軟重置：移動HEAD，保留更改在暫存區
git reset --soft HEAD~1

# 混合重置：移動HEAD，保留更改在工作區（默認）
git reset --mixed HEAD~1

# 硬重置：徹底丟棄所有更改
git reset --hard HEAD~1
```

⚠️ **警告：** 絕不要對已推送的公共分支使用 `git reset --hard`

---

## 5. 代碼審查輔助

### 差異對比命令

```bash
# 查看工作區與暫存區差異
git diff

# 查看暫存區與最後提交差異
git diff --cached

# 查看工作區與最後提交差異
git diff HEAD

# 比較兩個分支
git diff develop..feature/auth

# 只顯示文件名
git diff --name-only develop..feature/auth

# 可視化顯示差異
git difftool develop..feature/auth
```

### 查看誰修改了代碼

```bash
# 查看文件每行的修改者
git blame src/auth.js

# 顯示行號
git blame -L 100,150 src/auth.js

# 顯示提交信息
git blame -e src/auth.js
```

### 臨時保存工作進度

```bash
# 保存當前工作進度
git stash save "WIP: 認證模塊開發中"

# 帶未跟蹤文件
git stash -u

# 列出所有存儲
git stash list

# 應用最新存儲（不刪除）
git stash apply

# 應用並刪除存儲
git stash pop

# 應用特定存儲
git stash apply stash@{1}

# 刪除存儲
git stash drop stash@{0}

# 從存儲創建分支
git stash branch feature/temp-branch stash@{0}
```

---

## 6. 衝突解決

### 合併前預檢查

```bash
# 預覽合併結果（不實際合併）
git merge --no-ff --no-commit feature/auth

# 檢查是否有衝突
git status

# 中止合併
git merge --abort
```

### 解決衝突標記

```
<<<<<<< HEAD (當前分支)
function login() {
    return userAuth();
=======
function login() {
    return authenticate();
>>>>>>> feature/auth (要合併的分支)
```

### 可視化解決工具

```bash
# 打開合併工具
git mergetool

# 配置默認合併工具
git config --global merge.tool vscode
git config --global mergetool.vscode.cmd 'code --wait $MERGED'
```

### Rebase 變基操作

**使用場景：** 保持提交歷史線性，便於代碼審查。

```bash
# 拉取最新代碼併合併（變基方式）
git pull --rebase origin develop

# 交互式變基（強大！）
git rebase -i HEAD~5

# 可用命令：
# p, pick = 使用提交
# r, reword = 修改提交信息
# e, edit = 編輯提交
# s, squash = 合併到上一個提交
# f, fixup = 類似squash，但丟棄本提交信息
# d, drop = 刪除提交

# 解決衝突後繼續
git rebase --continue

# 放棄變基
git rebase --abort
```

⚠️ **黃金法則：** 永遠不要對已推送的公共分支進行rebase操作

---

## 7. 歷史記錄管理

### 查看提交歷史

```bash
# 標準日誌
git log

# 單行顯示
git log --oneline

# 圖形化顯示分支
git log --graph --oneline --all

# 顯示統計信息
git log --stat

# 顯示完整差異
git log -p

# 按作者過濾
git log --author="waicun li"

# 按日期過濾
git log --since="2024-01-01" --until="2024-01-31"

# 按關鍵字搜索
git log --grep="auth"

# 查看文件修改歷史
git log -- src/auth.js

# 美化輸出
git log --pretty=format:"%h %ad | %s%d [%an]" --date=short
```

### 搜索歷史記錄

```bash
# 搜索曾經出現過的代碼
git grep "search_term" $(git rev-list --all)

# 搜索特定提交中的代碼
git grep "search_term" abc1234

# 二分查找引入bug的提交
git bisect start
git bisect bad HEAD
git bisect good v1.0.0
# 測試代碼，標記好壞
git bisect good/bad
# 找到後重置
git bisect reset
```

### 修改最後一次提交

```bash
# 修改提交信息
git commit --amend

# 添加漏掉的文件
git add missed-file.js
git commit --amend --no-edit
```

⚠️ **注意：** 只有在提交未推送前才能使用amend

---

## 企業級最佳實踐總結

### ✅ 必須遵守
1. **永遠不在main/master直接提交**
2. **所有修改都通過Pull Request/Merge Request進行**
3. **提交前必須進行代碼審查**
4. **永遠不要對公共分支使用reset或rebase**
5. **使用revert而非reset撤銷已推送的代碼**

### ✅ 強烈建議
1. **使用功能分支開發，每個分支只做一件事**
2. **小步提交，確保每個提交都是可工作的狀態**
3. **經常拉取develop分支最新代碼**
4. **合併前運行所有測試**
5. **刪除已合併的分支**

### ✅ 推薦工具
- GitLens (VS Code擴展)
- SourceTree / Fork / GitKraken
- GitHub CLI / GitLab CLI
- Pre-commit hooks

---

## 常用快捷命令別名（推薦配置）

```bash
# 添加到 ~/.gitconfig
[alias]
    st = status
    co = checkout
    cb = checkout -b
    br = branch -a
    cm = commit -m
    df = diff
    dfc = diff --cached
    lg = log --graph --oneline --all --decorate
    ll = log --pretty=format:\"%h %ad | %s%d [%an]\" --date=short -10
    unstage = reset HEAD --
    last = log -1 HEAD
    who = shortlog -sn
    tags = tag -l
    branches = branch -a
    remotes = remote -v
    sync = pull --rebase && push
```
