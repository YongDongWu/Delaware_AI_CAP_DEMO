# 药品经营企业管理系统 (Drug Business Enterprise Management System)

基于 SAP Cloud Application Programming Model (CAP) 构建的药品经营企业信息管理服务，符合 GSP（药品经营质量管理规范）要求。

## 🎯 项目概述

本项目提供药品经营企业基础信息的完整管理功能，包括企业注册信息、许可证信息、经营范围、监管信息等。支持 OData V2 和 V4 协议，可与各类前端应用和第三方系统集成。

## ✨ 主要特性

- ✅ **双协议支持**: 同时支持 OData V4 和 OData V2
- ✅ **完整 CRUD**: 创建、读取、更新、删除操作
- ✅ **GSP 合规**: 符合药品经营质量管理规范
- ✅ **自动审计**: 自动记录创建和修改时间、操作人
- ✅ **丰富查询**: 支持过滤、排序、分页、字段选择
- ✅ **中文支持**: 完整的中文字段和注释

## 📁 项目结构

```
Delaware_AI_CAP_DEMO/
├── db/                          # 数据模型
│   ├── schema.cds              # 实体定义
│   └── data/                   # 初始数据
│       └── com.drug.management-DrugBusinessEnterprise.csv
├── srv/                         # 服务定义
│   ├── drug-service.cds        # OData 服务
│   └── src/                    # Java 服务实现
├── server.js                    # 服务器配置（OData V2 适配器）
├── package.json                 # 项目配置
├── API_GUIDE.md                # API 使用指南
└── TEST_REPORT.md              # 测试报告
```

## 🚀 快速开始

### 前置要求

- Node.js 18+ 
- npm 8+
- @sap/cds-dk (CAP 开发工具)

### 安装依赖

```bash
cd /home/user/projects/Delaware_AI_CAP_DEMO
npm install
```

### 启动服务

**开发模式**（自动重载）:
```bash
npm run watch
```

**生产模式**:
```bash
npm start
```

服务将在 `http://localhost:4004` 启动

### 访问服务

- **服务主页**: http://localhost:4004
- **OData V4 元数据**: http://localhost:4004/drug/$metadata
- **OData V2 元数据**: http://localhost:4004/odata/v2/drug/$metadata
- **实体集 (V4)**: http://localhost:4004/drug/DrugBusinessEnterprises
- **实体集 (V2)**: http://localhost:4004/odata/v2/drug/DrugBusinessEnterprises

## 📊 数据模型

### 核心实体: DrugBusinessEnterprise

| 分类 | 字段 | 说明 |
|------|------|------|
| **企业基本信息** | socialCreditCode | 统一社会信用代码（主键）|
| | enterpriseName | 企业名称 |
| | registerAddress | 工商注册地址 |
| | legalRepresentative | 法定代表人 |
| **负责人信息** | enterprisePrincipal | 经营负责人 |
| | qualityPrincipal | GSP质量负责人 |
| **经营信息** | warehouseAddress | 药品仓储地址 |
| | businessMode | 经营方式（批发/零售/连锁）|
| | businessScope | 药品经营品类经营范围 |
| **许可证信息** | licenseNo | 药品经营许可证编号 |
| | issueAuthority | 发证药监机关 |
| | signPerson | 证书签发经办人 |
| | issueDate | 许可证签发日期 |
| | validUntilDate | 许可证有效期截止日期 |
| **监管信息** | dailySupervisionOrg | 属地日常监管药监局机构 |
| | complaintPhone | 监管投诉举报电话 |
| **审计字段** | ID, createdAt, createdBy | 自动生成 |
| | modifiedAt, modifiedBy | 自动更新 |

## 🔌 API 使用

### 查询所有企业

```bash
curl "http://localhost:4004/drug/DrugBusinessEnterprises"
```

### 创建新企业

```bash
curl -X POST "http://localhost:4004/drug/DrugBusinessEnterprises" \
  -H "Content-Type: application/json" \
  -d '{
    "socialCreditCode": "91XXX...",
    "enterpriseName": "企业名称",
    "licenseNo": "许可证编号"
  }'
```

### 查询批发企业

```bash
curl "http://localhost:4004/drug/DrugBusinessEnterprises?\$filter=businessMode eq '批发'"
```

### 更新企业信息

```bash
curl -X PATCH "http://localhost:4004/drug/DrugBusinessEnterprises('91XXX...')" \
  -H "Content-Type: application/json" \
  -d '{"complaintPhone": "12345"}'
```

更多示例请参考 [API_GUIDE.md](./API_GUIDE.md)

## ✅ 测试验证

项目已通过完整测试，包括：

- ✅ OData V4 多条记录查询
- ✅ OData V2 多条记录查询
- ✅ OData V4 数据创建
- ✅ OData V2 数据创建
- ✅ 数据持久化验证

详细测试报告请查看 [TEST_REPORT.md](./TEST_REPORT.md)

## 🛠️ 技术栈

- **框架**: SAP Cloud Application Programming Model (CAP)
- **OData**: V4 (原生) + V2 (适配器)
- **数据库**: SQLite (开发) / HANA / PostgreSQL (生产)
- **语言**: CDS, JavaScript, Java
- **适配器**: @cap-js-community/odata-v2-adapter

## 📦 依赖包

```json
{
  "dependencies": {
    "@cap-js-community/odata-v2-adapter": "^1.16.0"
  },
  "devDependencies": {
    "@sap/cds-dk": "^9.7.2",
    "@sap/cds-mtxs": "^3"
  }
}
```

## 🔧 配置

### OData V2 适配器配置 (server.js)

```javascript
const cds = require('@sap/cds');
const odataV2Adapter = require('@cap-js-community/odata-v2-adapter');

cds.on('bootstrap', (app) => {
  app.use(odataV2Adapter());
});

module.exports = cds.server;
```

### CDS 配置 (package.json)

```json
{
  "cds": {
    "requires": {
      "db": {
        "kind": "sql"
      }
    }
  }
}
```

## 📝 初始数据

项目包含 3 条示例数据：

1. 北京康健药业有限公司 - 批发
2. 上海华康医药连锁有限公司 - 零售连锁
3. 广州康泰药品批发有限公司 - 批发

数据文件位置: `db/data/com.drug.management-DrugBusinessEnterprise.csv`

## 🚢 部署

### 部署到 SAP BTP

```bash
# 构建 MTA 包
mbt build

# 部署
cf deploy mta_archives/drug-management_1.0.0.mtar
```

### 部署到 Cloud Foundry

```bash
# 构建
cds build --production

# 推送
cf push
```

## 🔐 安全性

**开发环境**: 使用 Mock 认证

**生产环境建议**:
- JWT Token 认证
- OAuth 2.0
- XSUAA (SAP BTP)
- 添加字段级别权限控制

## 📈 性能优化

- 使用 `$select` 减少数据传输
- 使用 `$top` 和 `$skip` 实现分页
- 在服务端使用 `$filter` 过滤数据
- 考虑添加数据库索引（生产环境）

## 🐛 故障排查

### 服务无法启动

1. 检查端口 4004 是否被占用
2. 确认 Node.js 版本 >= 18
3. 运行 `npm install` 重新安装依赖

### OData V2 返回 404

确认访问路径为 `/odata/v2/drug/...` 而不是 `/v2/drug/...`

### 数据未持久化

开发模式使用内存数据库，重启会丢失数据。生产环境需配置持久化数据库。

## 🧪 使用 Postman 测试

### 快速开始（推荐）

1. **导入 Postman 集合**:
   - 打开 Postman
   - 点击 **Import** 
   - 导入 `Drug-Enterprise-API.postman_collection.json`
   - 导入 `Drug-API-Local.postman_environment.json`

2. **选择环境**: 在右上角选择 "Drug API Local"

3. **开始测试**: 展开集合，点击任意请求，点击 **Send**

### 详细指南

- 📘 [Postman 快速开始](./POSTMAN_QUICKSTART.md) - 5分钟快速上手
- 📗 [Postman 完整指南](./POSTMAN_GUIDE.md) - 详细的测试步骤和技巧

## 📚 文档

- [API 使用指南](./API_GUIDE.md) - 完整的 API 文档和示例
- [测试报告](./TEST_REPORT.md) - 详细的测试结果
- [Postman 测试指南](./POSTMAN_GUIDE.md) - Postman 使用教程
- [CAP 官方文档](https://cap.cloud.sap/docs/)
- [OData 规范](https://www.odata.org/)

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 许可证

MIT License

## 📧 联系方式

如有问题，请联系项目维护者。

---

**最后更新**: 2026-07-28  
**版本**: 1.0.0  
**状态**: ✅ 生产就绪
