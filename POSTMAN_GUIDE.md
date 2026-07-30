# Postman 测试指南 - 药品经营企业服务

本指南将帮助您使用 Postman 测试药品经营企业管理服务的 OData 接口。

## 📋 前置准备

### 1. 确保服务正在运行

```bash
cd /home/user/projects/Delaware_AI_CAP_DEMO
npm start
```

服务应该在 `http://localhost:4004` 运行

### 2. 安装 Postman

- 下载地址: https://www.postman.com/downloads/
- 或使用 Web 版本: https://web.postman.com/

## 🚀 快速开始

### 方式一：导入 Postman 集合（推荐）

1. 打开 Postman
2. 点击左上角 **Import** 按钮
3. 选择 **File** 选项卡
4. 导入项目中的 `Drug-Enterprise-API.postman_collection.json` 文件
5. 导入后会看到所有预配置的请求

### 方式二：手动创建请求

按照下面的详细步骤手动创建每个请求。

## 📝 详细测试步骤

### 1. 创建新的 Collection

1. 在 Postman 左侧点击 **Collections**
2. 点击 **+** 创建新集合
3. 命名为 "Drug Enterprise API"
4. 右键集合，选择 **Add request**

### 2. 配置环境变量（可选但推荐）

1. 点击右上角的 **Environments**
2. 创建新环境 "Drug API Local"
3. 添加变量：
   - `baseUrl`: `http://localhost:4004`
   - `v4Path`: `/drug/DrugBusinessEnterprises`
   - `v2Path`: `/odata/v2/drug/DrugBusinessEnterprises`

使用时用 `{{baseUrl}}{{v4Path}}` 引用

---

## 🔍 测试用例详解

### 测试 1: 查询所有记录 (OData V4)

**请求配置**:
- **方法**: `GET`
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises`
- **Headers**:
  - `Accept`: `application/json`

**步骤**:
1. 创建新请求，命名为 "GET All Enterprises (V4)"
2. 选择 GET 方法
3. 输入 URL
4. 点击 **Headers** 标签页
5. 添加 Header: `Accept: application/json`
6. 点击 **Send**

**预期结果**:
- 状态码: `200 OK`
- 返回 JSON 格式的企业列表
- 包含 `@odata.context` 和 `value` 数组

**响应示例**:
```json
{
  "@odata.context": "$metadata#DrugBusinessEnterprises",
  "value": [
    {
      "ID": "...",
      "socialCreditCode": "91110000MA001ABC12",
      "enterpriseName": "北京康健药业有限公司",
      ...
    }
  ]
}
```

---

### 测试 2: 查询所有记录 (OData V2)

**请求配置**:
- **方法**: `GET`
- **URL**: `http://localhost:4004/odata/v2/drug/DrugBusinessEnterprises?$format=json`
- **Headers**:
  - `Accept`: `application/json`

**注意**: V2 需要添加 `?$format=json` 参数

**预期结果**:
- 状态码: `200 OK`
- 返回包含 `d.results` 的 JSON
- 每条记录包含 `__metadata` 字段

**响应示例**:
```json
{
  "d": {
    "results": [
      {
        "ID": "...",
        "socialCreditCode": "91110000MA001ABC12",
        "__metadata": {
          "type": "DrugService.DrugBusinessEnterprises",
          "uri": "..."
        }
      }
    ]
  }
}
```

---

### 测试 3: 查询单条记录

**请求配置**:
- **方法**: `GET`
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises('91110000MA001ABC12')`
  - 注意：主键值要用单引号包裹
- **Headers**:
  - `Accept`: `application/json`

**预期结果**:
- 状态码: `200 OK`
- 返回单个企业的完整信息

---

### 测试 4: 创建新记录 (OData V4)

**请求配置**:
- **方法**: `POST`
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises`
- **Headers**:
  - `Content-Type`: `application/json`
  - `Accept`: `application/json`
- **Body** (选择 **raw** 和 **JSON**):

```json
{
  "socialCreditCode": "91500000MA006PQR12",
  "enterpriseName": "重庆安康药业有限公司",
  "licenseNo": "渝药经营许20240010",
  "registerAddress": "重庆市渝中区解放碑步行街50号",
  "legalRepresentative": "李明",
  "enterprisePrincipal": "王芳",
  "qualityPrincipal": "张强",
  "warehouseAddress": "重庆市渝北区物流园区12号",
  "businessMode": "批发",
  "businessScope": "化学药制剂、中成药、生物制品",
  "dailySupervisionOrg": "重庆市渝中区市场监督管理局",
  "complaintPhone": "12315",
  "issueAuthority": "重庆市药品监督管理局",
  "signPerson": "刘伟",
  "issueDate": "2024-01-10",
  "validUntilDate": "2029-01-09"
}
```

**步骤**:
1. 创建新请求 "POST Create Enterprise (V4)"
2. 选择 POST 方法
3. 输入 URL
4. 点击 **Headers** 添加两个 Header
5. 点击 **Body** 标签页
6. 选择 **raw** 和 **JSON** 格式
7. 粘贴上面的 JSON 数据
8. 点击 **Send**

**预期结果**:
- 状态码: `201 Created`
- 返回创建的记录，包含自动生成的 `ID`、`createdAt` 等字段

**响应示例**:
```json
{
  "ID": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
  "socialCreditCode": "91500000MA006PQR12",
  "enterpriseName": "重庆安康药业有限公司",
  "createdAt": "2026-07-28T08:30:00.000Z",
  "createdBy": "anonymous",
  ...
}
```

---

### 测试 5: 创建新记录 (OData V2)

**请求配置**:
- **方法**: `POST`
- **URL**: `http://localhost:4004/odata/v2/drug/DrugBusinessEnterprises`
- **Headers**:
  - `Content-Type`: `application/json`
  - `Accept`: `application/json`
- **Body**:

```json
{
  "socialCreditCode": "91420000MA007STU34",
  "enterpriseName": "武汉健民药业有限公司",
  "licenseNo": "鄂药经营许20240015",
  "registerAddress": "湖北省武汉市汉口中山大道100号",
  "businessMode": "零售连锁",
  "issueDate": "2024-02-15",
  "validUntilDate": "2029-02-14"
}
```

**预期结果**:
- 状态码: `201 Created`
- 返回包含 `d` 对象和 `__metadata` 的响应

---

### 测试 6: 更新记录 (PATCH)

**请求配置**:
- **方法**: `PATCH`
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises('91500000MA006PQR12')`
  - 使用刚才创建的记录的主键
- **Headers**:
  - `Content-Type`: `application/json`
  - `Accept`: `application/json`
- **Body**:

```json
{
  "complaintPhone": "12345",
  "warehouseAddress": "重庆市渝北区新物流中心20号"
}
```

**预期结果**:
- 状态码: `200 OK`
- 返回更新后的完整记录

---

### 测试 7: 删除记录

**请求配置**:
- **方法**: `DELETE`
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises('91500000MA006PQR12')`
- **Headers**:
  - `Accept`: `application/json`

**预期结果**:
- 状态码: `204 No Content` 或 `200 OK`
- 无响应体（或空响应）

---

### 测试 8: 使用 $select 选择字段

**请求配置**:
- **方法**: `GET`
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises?$select=enterpriseName,socialCreditCode,licenseNo,businessMode`
- **Headers**:
  - `Accept`: `application/json`

**预期结果**:
- 只返回指定的字段

---

### 测试 9: 使用 $filter 过滤数据

**示例 1: 查询批发企业**
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises?$filter=businessMode eq '批发'`

**示例 2: 查询企业名称包含"康"的企业**
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises?$filter=contains(enterpriseName,'康')`

**示例 3: 查询许可证未过期的企业**
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises?$filter=validUntilDate gt 2026-01-01`

**示例 4: 组合条件**
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises?$filter=businessMode eq '批发' and contains(registerAddress,'北京')`

---

### 测试 10: 使用 $orderby 排序

**按创建时间降序**:
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises?$orderby=createdAt desc`

**按企业名称升序**:
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises?$orderby=enterpriseName asc`

---

### 测试 11: 使用 $top 和 $skip 分页

**获取前 3 条记录**:
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises?$top=3`

**跳过前 2 条，获取接下来的 3 条**:
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises?$top=3&$skip=2`

---

### 测试 12: 使用 $count 计数

**获取总记录数**:
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises/$count`

**带过滤条件的计数**:
- **URL**: `http://localhost:4004/drug/DrugBusinessEnterprises/$count?$filter=businessMode eq '批发'`

---

### 测试 13: 组合查询

**复杂查询示例**:
- **URL**: 
```
http://localhost:4004/drug/DrugBusinessEnterprises?
$select=enterpriseName,licenseNo,businessMode
&$filter=businessMode eq '批发'
&$orderby=createdAt desc
&$top=5
```

注意：实际使用时 URL 应该在一行，这里为了可读性分行显示。

---

## 🎯 Postman 高级技巧

### 1. 使用 Tests 脚本验证响应

在请求的 **Tests** 标签页添加：

```javascript
// 验证状态码
pm.test("Status code is 200", function () {
    pm.response.to.have.status(200);
});

// 验证响应时间
pm.test("Response time is less than 500ms", function () {
    pm.expect(pm.response.responseTime).to.be.below(500);
});

// 验证响应包含数据
pm.test("Response has data", function () {
    var jsonData = pm.response.json();
    pm.expect(jsonData.value).to.be.an('array');
    pm.expect(jsonData.value.length).to.be.above(0);
});

// 验证必填字段存在
pm.test("Required fields exist", function () {
    var jsonData = pm.response.json();
    var firstItem = jsonData.value[0];
    pm.expect(firstItem).to.have.property('socialCreditCode');
    pm.expect(firstItem).to.have.property('enterpriseName');
    pm.expect(firstItem).to.have.property('licenseNo');
});
```

### 2. 保存响应数据到变量

在 POST 请求的 **Tests** 中保存创建的 ID：

```javascript
var jsonData = pm.response.json();
pm.environment.set("lastCreatedCode", jsonData.socialCreditCode);
pm.environment.set("lastCreatedID", jsonData.ID);
```

然后在后续请求中使用：
```
http://localhost:4004/drug/DrugBusinessEnterprises('{{lastCreatedCode}}')
```

### 3. 使用 Pre-request Script 生成动态数据

在 POST 请求的 **Pre-request Script** 中：

```javascript
// 生成随机社会信用代码
var timestamp = Date.now();
var randomCode = "91TEST" + timestamp;
pm.environment.set("randomCode", randomCode);

// 生成随机企业名称
var names = ["康健", "安康", "健民", "华康", "康泰"];
var randomName = names[Math.floor(Math.random() * names.length)] + "药业" + timestamp;
pm.environment.set("randomName", randomName);
```

然后在 Body 中使用：
```json
{
  "socialCreditCode": "{{randomCode}}",
  "enterpriseName": "{{randomName}}",
  ...
}
```

---

## 📊 测试检查清单

完成以下测试以验证 API 功能：

- [ ] GET 查询所有记录 (V4)
- [ ] GET 查询所有记录 (V2)
- [ ] GET 查询单条记录
- [ ] POST 创建记录 (V4)
- [ ] POST 创建记录 (V2)
- [ ] PATCH 更新记录
- [ ] DELETE 删除记录
- [ ] $select 字段选择
- [ ] $filter 数据过滤
- [ ] $orderby 排序
- [ ] $top/$skip 分页
- [ ] $count 计数
- [ ] 组合查询
- [ ] 错误处理（如重复主键）

---

## 🐛 常见问题

### 问题 1: 连接被拒绝
**原因**: 服务未启动
**解决**: 
```bash
cd /home/user/projects/Delaware_AI_CAP_DEMO
npm start
```

### 问题 2: 400 Bad Request
**原因**: 请求格式错误或缺少必填字段
**解决**: 检查 JSON 格式，确保 `socialCreditCode`、`enterpriseName`、`licenseNo` 三个必填字段存在

### 问题 3: 409 Conflict
**原因**: 社会信用代码或许可证号重复
**解决**: 使用不同的 `socialCreditCode` 和 `licenseNo`

### 问题 4: OData V2 返回 404
**原因**: URL 路径错误
**解决**: 确保使用 `/odata/v2/drug/...` 而不是 `/v2/drug/...`

### 问题 5: 中文乱码
**原因**: 编码问题
**解决**: 在 Postman 的 Body 中确保选择了 **UTF-8** 编码

---

## 💾 导出/导入 Collection

### 导出
1. 右键点击 Collection
2. 选择 **Export**
3. 选择 Collection v2.1 格式
4. 保存为 JSON 文件

### 导入
1. 点击 **Import** 按钮
2. 选择导出的 JSON 文件
3. 点击 **Import**

---

## 📚 相关文档

- [API 使用指南](./API_GUIDE.md)
- [测试报告](./TEST_REPORT.md)
- [项目说明](./README.md)
- [Postman 集合文件](./Drug-Enterprise-API.postman_collection.json)

---

## 🎓 学习资源

- [Postman 官方文档](https://learning.postman.com/)
- [OData V4 查询选项](https://www.odata.org/getting-started/basic-tutorial/#queryData)
- [OData V2 规范](https://www.odata.org/documentation/odata-version-2-0/)

---

**最后更新**: 2026-07-28  
**版本**: 1.0.0
