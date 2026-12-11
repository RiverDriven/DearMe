# DearMe 官网（发布镜像）

GitHub Pages 的发布源仓库，只存放站点产物与部署工作流。

- `index.html`：整站（四个视图、样式、脚本全部内联）
- `assets/`：图标与配图
- `library/v1.json`：给 DearMe App 的只读灵感清单，不含用户数据
- `.github/workflows/`：部署与产物完整性校验

线上地址：https://RiverDriven.github.io/DearMe/

文案表、生成脚本、文档真源不在本仓库，保留在本地与私有仓库。这里只接受同步后的发布产物；推送 `main` 即触发部署。
