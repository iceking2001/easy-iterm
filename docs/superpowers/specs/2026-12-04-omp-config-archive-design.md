# OMP 配置存档设计

## 意图

将用户的 OMP 模型角色配置和自定义模型定义纳入 easy-iterm 仓库，便于备份和迁移；仓库不得包含可用凭证或公司网关域名。

## 目标

- 新增 `.omp/agent/config.yml`，保留当前非敏感角色、偏好和任务代理覆盖配置。
- 新增 `.omp/agent/models.yml`，保留 provider/model 元数据和兼容选项，将网关主机替换为示例地址。
- 将 provider 的 `apiKey` 改为环境变量名称 `RDSEC_API_KEY`、`RDSEC_TYPESAFE_API_KEY`；不保存真实密钥。
- 在 README 中说明源文件、OMP 用户级目标路径、复制方式和本机密钥配置要求。

## 非目标

- 不复制或修改 `~/.omp/agent` 中的数据库、日志、会话、缓存、锁文件或其他运行时状态。
- 不修改本机 OMP 配置，不自动覆盖任何文件。
- 不将公司真实网关地址、API 密钥或其他凭证写入仓库。

## 方案

1. 原样复制 OMP 用户目录：最接近完整备份，但会包含凭证和大量机器运行时状态，拒绝。
2. 只记录当前模型名和角色，不保存 provider/model 定义：安全且精简，但无法完整还原自定义模型元数据，拒绝。
3. 保存两份可用的脱敏 YAML 模板，密钥用环境变量名、网关用占位地址；README 给出备份安装路径。采用此方案，兼顾配置可迁移性与安全性。

## 约束与待实现内容

- 源文件：`~/.omp/agent/config.yml` 与 `~/.omp/agent/models.yml`。
- 仓库模板：`.omp/agent/config.yml` 与 `.omp/agent/models.yml`。
- 用户选择使用占位网关地址；必须在本机副本中自行替换。
- OMP `models.yml` 的 `apiKey` 字段接受环境变量名称；环境变量在运行 OMP 的 shell 中提供。
- 验收：两个模板 YAML 可解析；不含原始密钥、实际内部主机或本机绝对路径；README 明确安装目标和敏感配置边界。
