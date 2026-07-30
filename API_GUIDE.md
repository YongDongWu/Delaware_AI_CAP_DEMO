# 药品经营企业服务 API 使用指南

## 🌐 服务概述

本服务提供药品经营企业基础信息的管理功能，支持 OData V2 和 V4 协议，符合 GSP（药品经营质量管理规范）要求。

**服务地址**: `http://localhost:4004`

## 📡 API 端点

### OData V4 (推荐)
```
基础路径: /drug
元数据:   /drug/$metadata
实体集:   /drug/DrugBusinessEnterprises
```

### OData V2 (兼容性)
```
基础路径: /odata/v2/drug
元数据:   /odata/v2/drug/$metadata
实体集:   /odata/v2/drug/DrugBusinessEnterprises
```

## 📋 数据模型

### DrugBusinessEnterprise (药品经营企业)

| 字段名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| `ID` | UUID | 自动 | 系统生成的唯一标识 |
| `socialCreditCode` | String(50) | ✅ | 统一社会信用代码（主键） |
| `enterpriseName` | String(255) | ✅ | 企业名称/主体企业全称 |
| `licenseNo` | String(100) | ✅ | 药品经营许可证编号 |
| `registerAddress` | String(500) | ❌ | 工商注册地址 |
| `legalRepresentative` | String(100) | ❌ | 法定代表人（企业法人） |
| `enterprisePrincipal` | String(100) | ❌ | 经营负责人 |
| `qualityPrincipal` | String(100) | ❌ | GSP质量负责人 |
| `warehouseAddress` | String(500) | ❌ | 药品仓储地址 |
| `businessMode` | String(100) | ❌ | 经营方式（批发/零售/连锁等） |
| `businessScope` | LargeString | ❌ | 药品经营品类经营范围 |
| `issueAuthority` | String(200) | ❌ | 许可证发证药监机关 |
| `signPerson` | String(100) | ❌ | 证书签发经办人 |
| `issueDate` | Date | ❌ | 许可证签发日期 |
| `validUntilDate` | Date | ❌ | 许可证有效期截止日期 |
| `dailySupervisionOrg` | String(200) | ❌ | 属地日常监管药监局机构 |
| `complaintPhone` | String(50) | ❌ | 监管投诉举报电话 |
| `createdAt` | DateTime | 自动 | 记录创建时间 |
| `createdBy` | String | 自动 | 创建人 |
| `modifiedAt` | DateTime | 自动 | 记录更新时间 |
| `modifiedBy` | String | 自动 | 修改人 |

## 🔍 查询操作 (GET)

### 1. 查询所有记录

**OData V4**:
```http
GET /drug/DrugBusinessEnterprises
Accept: application/json
```

**OData V2**:
```http
GET /odata/v2/drug/DrugBusinessEnterprises?$format=json
Accept: application/json
```

**响应示例 (V4)**:
```json
{
  "@odata.context": "$metadata#DrugBusinessEnterprises",
  "value": [
    {
      "ID": "8df2a880-6402-41ec-9e0c-582d2f0cb684",
      "socialCreditCode": "91110000MA001ABC12",
      "enterpriseName": "北京康健药业有限公司",
      "licenseNo": "京药经营许20210001",
      "businessMode": "批发",
      "createdAt": "2026-07-28T07:00:32.703Z"
    }
  ]
}
```

### 2. 查询单条记录

**按主键查询**:
```http
GET /drug/DrugBusinessEnterprises('91110000MA001ABC12')
```

**按 ID 查询**:
```http
GET /drug/DrugBusinessEnterprises(ID=8df2a880-6402-41ec-9e0c-582d2f0cb684,socialCreditCode='91110000MA001ABC12')
```

### 3. 选择特定字段

```http
GET /drug/DrugBusinessEnterprises?$select=enterpriseName,socialCreditCode,licenseNo,businessMode
```

### 4. 过滤查询

**按经营方式过滤**:
```http
GET /drug/DrugBusinessEnterprises?$filter=businessMode eq '批发'
```

**按企业名称模糊查询**:
```http
GET /drug/DrugBusinessEnterprises?$filter=contains(enterpriseName,'康健')
```

**组合条件**:
```http
GET /drug/DrugBusinessEnterprises?$filter=businessMode eq '批发' and contains(registerAddress,'北京')
```

**日期范围查询**:
```http
GET /drug/DrugBusinessEnterprises?$filter=validUntilDate gt 2025-01-01
```

### 5. 排序

```http
GET /drug/DrugBusinessEnterprises?$orderby=createdAt desc
```

### 6. 分页

```http
GET /drug/DrugBusinessEnterprises?$top=10&$skip=0
```

### 7. 计数

```http
GET /drug/DrugBusinessEnterprises/$count
```

**带过滤的计数**:
```http
GET /drug/DrugBusinessEnterprises/$count?$filter=businessMode eq '批发'
```

## ➕ 创建操作 (POST)

### OData V4

```http
POST /drug/DrugBusinessEnterprises
Content-Type: application/json

{
  "socialCreditCode": "91510000MA004JKL78",
  "enterpriseName": "成都康宁药业有限公司",
  "licenseNo": "川药经营许20220015",
  "registerAddress": "四川省成都市高新区天府大道200号",
  "legalRepresentative": "赵敏",
  "enterprisePrincipal": "钱伟",
  "qualityPrincipal": "孙强",
  "warehouseAddress": "成都市高新区医药园区8号",
  "businessMode": "批发",
  "businessScope": "化学药制剂、中药饮片、医疗器械",
  "dailySupervisionOrg": "成都市高新区市场监督管理局",
  "complaintPhone": "12315",
  "issueAuthority": "四川省药品监督管理局",
  "signPerson": "吴刚",
  "issueDate": "2022-05-10",
  "validUntilDate": "2027-05-09"
}
```

### OData V2

```http
POST /odata/v2/drug/DrugBusinessEnterprises
Content-Type: application/json

{
  "socialCreditCode": "91330000MA005MNO90",
  "enterpriseName": "杭州健康医药有限公司",
  "licenseNo": "浙药经营许20230020",
  "registerAddress": "浙江省杭州市西湖区文三路100号",
  "businessMode": "零售",
  "issueDate": "2023-03-15",
  "validUntilDate": "2028-03-14"
}
```

**成功响应 (201 Created)**:
```json
{
  "ID": "3e01a5d8-9cce-4ebe-8ee3-64f5e4abbba2",
  "socialCreditCode": "91510000MA004JKL78",
  "enterpriseName": "成都康宁药业有限公司",
  "createdAt": "2026-07-28T07:04:55.514Z",
  "createdBy": "anonymous",
  ...
}
```

## ✏️ 更新操作 (PATCH/PUT)

### 部分更新 (PATCH) - 推荐

```http
PATCH /drug/DrugBusinessEnterprises('91510000MA004JKL78')
Content-Type: application/json

{
  "complaintPhone": "12345",
  "warehouseAddress": "新的仓储地址"
}
```

### 完整更新 (PUT)

```http
PUT /drug/DrugBusinessEnterprises('91510000MA004JKL78')
Content-Type: application/json

{
  "socialCreditCode": "91510000MA004JKL78",
  "enterpriseName": "成都康宁药业有限公司",
  "licenseNo": "川药经营许20220015",
  ...
}
```

## ❌ 删除操作 (DELETE)

```http
DELETE /drug/DrugBusinessEnterprises('91510000MA004JKL78')
```

**成功响应 (204 No Content)**

## 🛠️ cURL 示例

### 查询所有记录
```bash
curl -X GET "http://localhost:4004/drug/DrugBusinessEnterprises" \
  -H "Accept: application/json"
```

### 创建新记录
```bash
curl -X POST "http://localhost:4004/drug/DrugBusinessEnterprises" \
  -H "Content-Type: application/json" \
  -d '{
    "socialCreditCode": "91XXX...",
    "enterpriseName": "企业名称",
    "licenseNo": "许可证编号"
  }'
```

### 更新记录
```bash
curl -X PATCH "http://localhost:4004/drug/DrugBusinessEnterprises('91XXX...')" \
  -H "Content-Type: application/json" \
  -d '{
    "complaintPhone": "12345"
  }'
```

### 删除记录
```bash
curl -X DELETE "http://localhost:4004/drug/DrugBusinessEnterprises('91XXX...')"
```

## 🌐 JavaScript/TypeScript 示例

### 使用 Fetch API

```javascript
// 查询所有记录
const response = await fetch('http://localhost:4004/drug/DrugBusinessEnterprises');
const data = await response.json();
console.log(data.value);

// 创建新记录
const newEnterprise = {
  socialCreditCode: '91XXX...',
  enterpriseName: '企业名称',
  licenseNo: '许可证编号'
};

const createResponse = await fetch('http://localhost:4004/drug/DrugBusinessEnterprises', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json'
  },
  body: JSON.stringify(newEnterprise)
});

const created = await createResponse.json();
console.log('创建成功:', created);
```

### 使用 Axios

```javascript
import axios from 'axios';

const api = axios.create({
  baseURL: 'http://localhost:4004/drug'
});

// 查询
const enterprises = await api.get('/DrugBusinessEnterprises');
console.log(enterprises.data.value);

// 创建
const newData = await api.post('/DrugBusinessEnterprises', {
  socialCreditCode: '91XXX...',
  enterpriseName: '企业名称',
  licenseNo: '许可证编号'
});

// 更新
await api.patch("/DrugBusinessEnterprises('91XXX...')", {
  complaintPhone: '12345'
});

// 删除
await api.delete("/DrugBusinessEnterprises('91XXX...')");
```

## ⚠️ 错误处理

### 常见错误码

| 状态码 | 说明 | 处理建议 |
|--------|------|----------|
| 400 | 请求参数错误 | 检查必填字段和数据格式 |
| 404 | 资源不存在 | 确认记录是否存在 |
| 409 | 冲突（如唯一键重复） | 检查 socialCreditCode 或 licenseNo 是否重复 |
| 500 | 服务器内部错误 | 查看服务器日志 |

### 错误响应示例

```json
{
  "error": {
    "code": "400",
    "message": "必填字段缺失: enterpriseName",
    "target": "enterpriseName"
  }
}
```

## 🔐 认证与授权

当前服务使用 Mock 认证模式（开发环境）。

生产环境建议配置：
- JWT Token 认证
- OAuth 2.0
- XSUAA (SAP BTP)

## 📚 更多资源

- [OData V4 规范](https://www.odata.org/documentation/)
- [SAP CAP 文档](https://cap.cloud.sap/docs/)
- [服务元数据](http://localhost:4004/drug/$metadata)
- [测试报告](./TEST_REPORT.md)

## 💡 最佳实践

1. **使用 $select** 减少数据传输量
2. **使用分页** 处理大量数据
3. **使用 $filter** 在服务端过滤数据
4. **PATCH vs PUT**: 优先使用 PATCH 进行部分更新
5. **错误处理**: 始终检查响应状态码
6. **日期格式**: V4 使用 ISO 8601，V2 使用 `/Date(timestamp)/`
