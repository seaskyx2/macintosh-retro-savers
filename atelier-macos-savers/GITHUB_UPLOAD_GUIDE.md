# GitHub 上传完整指南（含自动编译与 Release 发布）

本目录已经内置了完整的 `.gitignore`、`LICENSE`、`README.md` 与 `.github/workflows/build.yml`，解压后任选下面一种方式即可直接上传到你的 GitHub。

## 方式一：终端一键上传（推荐，30 秒搞定）

1. 在 GitHub 网页右上角点击 **+ → New repository**：
   - Repository name 填 `atelier-macos-savers`（可自定义）
   - 选 **Public** 或 **Private**
   - **不要勾选** Add a README file / .gitignore / license（保持空仓库）
2. 在终端进入解压后的 `atelier-macos-savers` 目录，运行：
   ```bash
   ./upload_to_github.sh https://github.com/你的用户名/atelier-macos-savers.git
   ```
   *(如果你本机已安装并登录过 `gh` CLI，直接运行 `./upload_to_github.sh` 会自动帮你新建仓库并推送)*

## 方式二：GitHub 网页端直接上传（不用命令行）

1. 在 GitHub 新建空仓库后，点击页面上的 **uploading an existing file**。
2. 把文件夹内所有文件直接拖进网页提交即可。
   > 注意：网页端拖拽默认会忽略以 `.` 开头的隐藏文件夹 `.github`。若想启用自动编译，请提交后在仓库网页点 **Add file → Create new file**，路径输入 `.github/workflows/build.yml`，把本地同名文件内容粘贴进去即可。

## 常见上传问题排查

- **推送 `.github/workflows/build.yml` 报错 `refusing to allow a Personal Access Token to create or update workflow`**：
  - 使用 HTTPS + Token 推送时，Token 必须额外勾选 **`workflow`** 权限（Classic Token 勾 `repo` + `workflow`；Fine-grained Token 勾 `Contents: Read and write` + `Workflows: Read and write`）。
  - 使用 SSH (`git@github.com:...`) 或 `gh auth login` 则默认支持推送 workflow，无此限制。
- **如何自动发布带下载包的 GitHub Release？**
  - 推完代码后打一个 `v1.0.0` 标签即可自动触发编译并把 6 个 `.saver.zip` 和合集包挂到 Releases 页面：
    ```bash
    git tag v1.0.0
    git push origin v1.0.0
    ```
