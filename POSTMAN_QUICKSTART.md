# Postman 快速开始指南

## 🚀 5分钟快速测试

### 步骤 1: 启动服务 (30秒)

```bash
cd /home/user/projects/Delaware_AI_CAP_DEMO
npm start
```

等待看到：
```
[cds] - server listening on { url: 'http://localhost:4004' }
```

### 步骤 2: 导入 Postman 集合 (1分钟)

1. 打开 Postman
2. 点击左上角 **Import** 按钮
3. 点击 **files** 选项卡
4. 选择以下两个文件：
   - `Drug-Enterprise-API.postman_collection.json` (API 请求集合)
   - `Drug-API-Local.postman_environment.json` (环境配置)
5. 点击 **Import**

### 步骤 3: 选择环境 (10秒)

在 Postman 右上角的环境下拉菜单中选择 **Drug API Local**

### 步骤 4: 开始测试 (3分钟)

#### 测试 1: 查询所有企业 ✅

1. 在左侧找到 **Drug Enterprise API** 集合
2. 展开 **OData V4** 文件夹
3. 点击 **1. 查询所有企业**
4. 点击右上角蓝色 **Send** 按钮
5. 查看返回的 JSON 数据

**预期结果**: 
- 状态码: `200 OK`
- 返回 5 条企业记录

#### 测试 2: 创建新企业 ✅

1. 点击 **3. 创建新企业**
2. 查看 **Body** 标签页的 JSON 数据
3. **修改** `socialCreditCode` 为唯一值（例如添加时间戳）：
   ```json
   "socialCreditCode": "91500000MA006PQR99"
   ```
4. 点击 **Send**
5. 查看返回的新创建的记录

**预期结果**:
- 状态码: `201 Created`
- 返回包含自动生成的 `ID` 和 `createdAt`

#### 测试 3: 过滤查询 ✅

1. 点击 **7. $filter - 过滤批发企业**
2. 点击 **Send**
3. 查看只返回批发企业的结果

**预期结果**:
- 状态码: `200 OK`
- 只返回 `businessMode` 为 "批发" 的企业

---

## 📝 常用测试场景

### 场景 1: 完整的 CRUD 测试流程

```
1. 创建 → 3. 创建新企业
2. 查询 → 2. 查询单个企业（使用刚创建的 socialCreditCode）
3. 更新 → 4. 更新企业信息
4. 删除 → 5. 删除企业
```

### 场景 2: 查询功能测试

```
基础查询 → 1. 查询所有企业
字段选择 → 6. $select - 选择字段
条件过滤 → 7. $filter - 过滤批发企业
模糊查询 → 8. $filter - 模糊查询企业名称
排序     → 9. $orderby - 排序
分页     → 10. $top & $skip - 分页
计数     → 11. $count - 计数
组合查询 → 12. 组合查询
```

### 场景 3: OData V2 兼容性测试

```
查询 → OData V2 → 1. 查询所有企业 (V2)
创建 → OData V2 → 2. 创建新企业 (V2)
过滤 → OData V2 → 3. $filter - 过滤 (V2)
```

---

## 🎯 测试技巧

### 技巧 1: 使用环境变量

在请求 URL 中使用变量：
```
{{baseUrl}}{{v4BasePath}}/{{entitySet}}
```

等同于：
```
http://localhost:4004/drug/DrugBusinessEnterprises
```

### 技巧 2: 保存创建的记录 ID

在 **3. 创建新企业** 的 **Tests** 标签页添加：

```javascript
// 保存创建的记录信息
var jsonData = pm.response.json();
pm.environment.set("lastCreatedCode", jsonData.socialCreditCode);
pm.environment.set("lastCreatedID", jsonData.ID);

// 打印到控制台
console.log("Created Code:", jsonData.socialCreditCode);
console.log("Created ID:", jsonData.ID);
```

然后在后续请求中使用：
```
http://localhost:4004/drug/DrugBusinessEnterprises('{{lastCreatedCode}}')
```

### 技巧 3: 自动生成测试数据

在 **3. 创建新企业** 的 **Pre-request Script** 标签页添加：

```javascript
// 生成唯一的社会信用代码
var timestamp = Date.now();
var randomCode = "91TEST" + timestamp;
pm.environment.set("randomCode", randomCode);

// 生成唯一的许可证号
var randomLicense = "测试许可证" + timestamp;
pm.environment.set("randomLicense", randomLicense);

console.log("Generated Code:", randomCode);
```

然后在 Body 中使用：
```json
{
  "socialCreditCode": "{{randomCode}}",
  "licenseNo": "{{randomLicense}}",
  ...
}
```

### 技巧 4: 添加自动化测试断言

在任意请求的 **Tests** 标签页添加：

```javascript
// 测试状态码
pm.test("Status code is 200", function () {
    pm.response.to.have.status(200);
});

// 测试响应时间
pm.test("Response time < 500ms", function () {
    pm.expect(pm.response.responseTime).to.be.below(500);
});

// 测试响应内容
pm.test("Response has data", function () {
    var jsonData = pm.response.json();
    pm.expect(jsonData.value).to.be.an('array');
});

// 测试必填字段
pm.test("Required fields exist", function () {
    var jsonData = pm.response.json();
    var item = jsonData.value[0];
    pm.expect(item).to.have.property('socialCreditCode');
    pm.expect(item).to.have.property('enterpriseName');
    pm.expect(item).to.have.property('licenseNo');
});
```

---

## 🔧 修改请求示例

### 修改查询参数

**原始请求**:
```
GET http://localhost:4004/drug/DrugBusinessEnterprises?$top=3
```

**修改为获取前 10 条**:
1. 点击请求
2. 点击 **Params** 标签页
3. 找到 `$top` 参数
4. 修改值为 `10`
5. 点击 **Send**

### 修改创建的数据

1. 点击 **3. 创建新企业**
2. 点击 **Body** 标签页
3. 修改 JSON 中的任何字段
4. 点击 **Send**

**示例修改**:
```json
{
  "socialCreditCode": "91YOUR_UNIQUE_CODE",
  "enterpriseName": "您的企业名称",
  "licenseNo": "您的许可证号",
  "businessMode": "零售",
  ...
}
```

### 修改过滤条件

**查询零售企业**:
```
$filter=businessMode eq '零售'
```

**查询特定地区的企业**:
```
$filter=contains(registerAddress,'北京')
```

**组合条件**:
```
$filter=businessMode eq '批发' and contains(registerAddress,'北京')
```

---

## 📊 查看响应数据

### JSON 格式化查看

Postman 会自动格式化 JSON 响应，点击响应区域的不同标签：

- **Pretty**: 格式化的 JSON（推荐）
- **Raw**: 原始文本
- **Preview**: 预览视图

### 复制响应数据

1. 在响应区域右上角找到 `···` 菜单
2. 选择 **Copy response**
3. 可以粘贴到其他工具分析

### 保存响应示例

1. 点击 **Save Response**
2. 选择 **Save as example**
3. 为示例命名
4. 下次可以直接查看示例响应

---

## ⚠️ 常见问题快速解决

### ❌ 连接被拒绝 (Connection Refused)

**原因**: 服务未启动

**解决**:
```bash
cd /home/user/projects/Delaware_AI_CAP_DEMO
npm start
```

### ❌ 400 Bad Request

**原因**: 缺少必填字段

**解决**: 确保包含以下必填字段：
- `socialCreditCode` ✅
- `enterpriseName` ✅
- `licenseNo` ✅

### ❌ 409 Conflict

**原因**: 社会信用代码或许可证号重复

**解决**: 修改 `socialCreditCode` 和 `licenseNo` 为唯一值

### ❌ 404 Not Found (OData V2)

**原因**: V2 路径错误

**正确路径**: `/odata/v2/drug/...`
**错误路径**: `/v2/drug/...`

---

## 📚 下一步

完成快速测试后，您可以：

1. 📖 阅读完整的 [Postman 测试指南](./POSTMAN_GUIDE.md)
2. 📘 查看 [API 使用指南](./API_GUIDE.md)
3. 📊 查看 [测试报告](./TEST_REPORT.md)
4. 🔧 运行自动化测试脚本: `./test-api.sh`

---

## 💡 提示

- ✅ 先测试 GET 请求（查询），再测试 POST（创建）
- ✅ 每次创建记录时使用唯一的 `socialCreditCode`
- ✅ 使用 Collection Runner 批量运行所有测试
- ✅ 使用环境变量避免硬编码 URL
- ✅ 添加 Tests 脚本实现自动化验证

---

**快速帮助**:
- 集合文件: `Drug-Enterprise-API.postman_collection.json`
- 环境文件: `Drug-API-Local.postman_environment.json`
- 详细指南: `POSTMAN_GUIDE.md`

**服务状态检查**:
```bash
curl http://localhost:4004
```

祝测试顺利！🎉
