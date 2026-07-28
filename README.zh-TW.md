# Agentic SDD Starter

[English](README.md)

這是一個給 Claude Code、Codex 與 GitHub Copilot 共用的規格驅動開發（Specification-Driven Development, SDD）專案範本。

它讓本機 Coding Agent 遵循同一份作業契約：先訪談開發人員、把意圖整理成經確認的規格，再以小迴圈實作、蒐集證據，必要時停下來交由人類決策。

## 快速開始

Windows：

```bat
scripts\init-sdd.bat
```

macOS / Linux：

```sh
chmod +x scripts/*.sh
./scripts/init-sdd.sh
```

初始化程式會在 `specs/<feature-id>/` 建立一組功能文件。

驗證草稿結構：

```sh
./scripts/validate-sdd.sh specs/001-example
```

驗證是否達到可發 PR 的證據閘門：

```sh
./scripts/validate-sdd.sh --ready specs/001-example
```

Windows 可用 `scripts\validate-sdd.bat`，參數相同。

## 工作流程

```mermaid
flowchart LR
    A["需求輸入"] --> B["Agent 訪談與調修"]
    B --> C{"開發人員已確認？"}
    C -- "否" --> B
    C -- "是" --> D["規劃最小切片"]
    D --> E["實作"]
    E --> F["執行檢查並記錄證據"]
    F --> G{"符合驗收條件？"}
    G -- "否" --> D
    G -- "是" --> H["建立或更新 PR"]
    H --> I["分類 Review 意見"]
    I --> J{"需要人類決策？"}
    J -- "是" --> K["通知人類審查"]
    J -- "否" --> D
```

本專案使用可驗證的證據閘門，不宣稱主觀的「信心 100%」。只有在規格已核准、驗收條件有對應證據、必要檢查完成、風險與 Review 處置均有紀錄時，才可標示為可供人類審查。

## 專案結構

- `AGENTS.md`：Codex 與其他可讀取 repository instruction 的 Agent 共用契約。
- `CLAUDE.md`：Claude Code 入口。
- `.github/copilot-instructions.md`：GitHub Copilot 的實作與 Review 指引。
- `templates/`：需求、SDD、實作計畫與測試證據範本。
- `scripts/`：Windows、macOS、Linux 的互動式初始化與驗證工具。
- `specs/`：每項功能各自的規格工作區。
- `docs/`：完整流程與 Agent 作業契約。

## 邊界

- `requirements.md` 的狀態仍為 `draft` 時，不得開始功能實作。
- 安全、隱私、授權、公開 API、資料遷移、破壞性操作與架構決策，必須取得人類明確核准。
- 通過驗證程式只代表文件閘門完整，不代表軟體必然正確；仍須 CI、測試、Review 與人類判斷。
- 規格與證據不得包含密碼、Token、私鑰、Cookie 或個資。

## 測試

腳本不需要第三方套件。請至少驗證正常、邊界、失敗與回歸案例：

```sh
./scripts/init-sdd.sh --feature-id 001-example --title "範例功能" --non-interactive
./scripts/validate-sdd.sh specs/001-example
./scripts/validate-sdd.sh --ready specs/001-example
```

在規格尚未核准且仍有未解決欄位時，最後一個命令應該失敗。

## 貢獻

請保持變更小而可審查。若調整範本契約，須同步更新兩種平台的實作，並測試正常、邊界、失敗與回歸案例。

## 授權

[MIT](LICENSE)
