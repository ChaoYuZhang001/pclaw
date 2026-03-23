# PClaw - 医院专用AI助手

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Node.js Version](https://img.shields.io/node/v/pclaw.svg)](https://nodejs.org/)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.3-blue.svg)](https://www.typescriptlang.org/)

> 基于OpenClaw框架开发的医院专用AI助手，为医疗工作者提供智能问答、辅助诊断、病历生成等服务。

## 🎯 功能特性

### 核心功能
- 🏥 **智能临床问答** - 基于RAG的医疗知识问答，支持指南、药品、病理查询
- 🔬 **辅助诊断决策** - 症状分析→鉴别诊断→检查建议，提高基层医生诊断准确率
- 📝 **智能病历生成** - 对话式病历文书生成，大幅提升医生工作效率
- 💊 **用药安全检查** - 药物相互作用、禁忌症、剂量调整，降低用药错误
- 📱 **患者健康教育** - 个性化健康教育内容，提高患者依从性

### 技术特点
- 🔌 **多渠道接入** - 支持飞书、企业微信、Web等多渠道
- 🤖 **多模型切换** - 智能路由最优AI模型（通义千问、GPT-4等）
- 🔒 **数据安全** - 符合HIPAA和等保三级要求，私有化部署
- 📊 **知识图谱** - 医疗知识图谱推理，提供精准的医学建议
- 🔗 **系统集成** - 无缝对接HIS/PACS/LIS系统

## 🏗️ 系统架构

```
用户层（医生/护士/患者）
    ↓
应用层（PClaw + OpenClaw Gateway）
    ↓
AI服务层（医疗大模型 + RAG + 知识图谱）
    ↓
数据层（HIS/PACS/LIS + 医疗知识库）
```

## 🚀 快速开始

### 环境要求
- Node.js >= 18.0.0
- npm >= 9.0.0
- PostgreSQL >= 15
- Redis >= 7
- Milvus >= 2.3

### 安装

```bash
# 克隆仓库
git clone https://github.com/ctbz/pclaw.git
cd pclaw

# 安装依赖
npm install

# 复制环境变量
cp .env.example .env

# 编辑.env文件，填入配置信息
vim .env

# 初始化数据库
npm run init

# 启动开发服务器
npm run dev
```

### Docker部署

```bash
# 使用Docker Compose一键启动
docker-compose up -d

# 查看日志
docker-compose logs -f pclaw
```

## 📁 项目结构

```
pclaw/
├── src/
│   ├── extensions/          # 扩展插件
│   │   ├── his-connector/   # HIS数据连接器
│   │   ├── ai-diagnosis/    # AI诊断API集成
│   │   └── scan-listener/   # 病理扫描监听器
│   ├── skills/              # AI技能
│   │   ├── medical-qa/      # 医疗问答
│   │   ├── diagnosis/       # 辅助诊断
│   │   ├── emr-generation/  # 病历生成
│   │   └── drug-check/      # 用药检查
│   ├── agents/              # 智能体
│   │   ├── pclaw-doctor.ts  # 医生助手
│   │   ├── pclaw-nurse.ts   # 护士助手
│   │   └── pclaw-patient.ts # 患者助手
│   ├── jobs/                # 定时任务
│   │   ├── his-sync.ts      # HIS数据同步
│   │   ├── scan-monitor.ts  # 扫描监控
│   │   └── health-check.ts  # 健康检查
│   ├── models/              # 数据模型
│   ├── services/            # 业务服务
│   ├── utils/               # 工具函数
│   └── config/              # 配置文件
├── tests/                   # 测试
├── docs/                    # 文档
├── scripts/                 # 脚本
├── openclaw.yaml           # OpenClaw配置
├── package.json
└── README.md
```

## 🔧 配置说明

### openclaw.yaml
- `gateway` - 网关配置（端口、SSL）
- `channels` - 渠道配置（飞书、企业微信）
- `extensions` - 扩展配置（HIS、AI诊断等）
- `skills` - 技能配置
- `agents` - 智能体配置
- `models` - AI模型配置
- `database` - 数据库配置
- `security` - 安全配置

详细配置说明请查看 [docs/configuration.md](docs/configuration.md)

## 📖 使用示例

### 医疗问答
```
医生：高血压合并糖尿病患者的降压药选择？
PClaw：根据最新指南，推荐ACEI/ARB类（缬沙坦）首选，
      避免使用噻嗪类利尿剂。[查看详细指南]
```

### 辅助诊断
```
医生：患者45岁男性，右侧胸痛3天，伴发热38.5℃
PClaw：可能诊断排序：肋软骨炎(65%) → 肺栓塞(20%) → 带状疱疹(10%)
      [查看详细依据] [查看检查建议]
```

### 病历生成
```
医生：帮我写一份心内科门诊病历
PClaw：[收集患者信息] → [填写各段落] → [生成标准病历]
      [保存到HIS] [编辑] [重新生成]
```

### 用药检查
```
医生：给65岁肾功不全患者处方阿司匹林+美托洛尔+缬沙坦
PClaw：⚠️ 缬沙坦剂量偏高，建议起始剂量40mg（当前80mg）
      [查看详细依据] [推荐剂量调整]
```

## 🔐 安全与合规

- ✅ 符合HIPAA隐私保护要求
- ✅ 满足等保三级安全标准
- ✅ 支持私有化部署
- ✅ 全链路数据加密（AES-256）
- ✅ 完整审计日志（保存6年）
- ✅ 细粒度权限控制（RBAC+ABAC）
- ✅ 数据脱敏处理

## 📊 技术栈

- **框架**: OpenClaw、Express
- **语言**: TypeScript
- **AI模型**: 通义千问、GPT-4、妙岐医疗
- **数据库**: PostgreSQL、Redis、Milvus、Neo4j
- **消息队列**: RabbitMQ
- **容器**: Docker、Kubernetes

## 🤝 贡献指南

欢迎贡献代码！请查看 [CONTRIBUTING.md](CONTRIBUTING.md)

## 📄 许可证

MIT License - 详见 [LICENSE](LICENSE)

## 👥 团队

- **项目负责人**: 张超宇
- **技术支持**: [GitHub Issues](https://github.com/ctbz/pclaw/issues)

## 📮 联系方式

- 邮箱: 2900814034@qq.com
- GitHub: https://github.com/ctbz/pclaw

---

**世界就是一个巨大的草台班子，但我们可以选择不摆烂。** 🌾
