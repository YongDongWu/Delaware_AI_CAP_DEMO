# Basic Auth 认证信息

## ✅ 服务已重启成功

**服务状态**: ✅ 运行中  
**认证模式**: `basic` (Basic Authentication)  
**服务地址**: http://localhost:4004

**日志确认**:
```
[cds] - using auth strategy { kind: 'basic' }
[cds] - server listening on { url: 'http://localhost:4004' }
```

---

## 🔐 可用的测试账号

根据 `.cdsrc-private.json` 配置，以下是可用的测试账号：

### 账号 1: 管理员
```
用户名: admin
密码: admin123
角色: admin
```

### 账号 2: 普通用户
```
用户名: user
密码: user123
角色: user
```

### 账号 3: 访客
```
用户名: guest
密码: guest123
角色: guest
```

---

## 🧪 在 Postman 中配置

### 方法 1: Collection 级别配置（推荐）

1. 右键点击 **Drug Enterprise API** 集合
2. 选择 **Edit**
3. 点击 **Authorization** 标签页
4. **Type** 选择 **Basic Auth**
5. 输入认证信息：
   ```
   Username: admin
   Password: admin123
   ```
6. 点击 **Update**

✅ 现在集合中的所有请求都会使用这个认证！

### 方法 2: 单个请求配置

1. 打开任意请求
2. 点击 **Authorization** 标签页
3. **Type** 选择 **Basic Auth**（不选 Inherit）
4. 输入：
   ```
   Username: admin
   Password: admin123
   ```
5. 点击 **Send**

### 方法 3: 使用环境变量

1. 点击右上角 **Environments**
2. 选择 **Drug API Local** 环境
3. 添加/修改变量：
   ```
   username: admin
   password: admin123
   ```
4. 在 Authorization 中使用：
   ```
   Username: {{username}}
   Password: {{password}}
   ```

---

## 🔍 测试认证

### 测试 1: 无认证访问（应该失败）

**cURL**:
```bash
curl http://localhost:4004/drug/DrugBusinessEnterprises
```

**预期结果**: `Unauthorized` 或 `401`

### 测试 2: 使用 admin 账号

**cURL**:
```bash
curl -u admin:admin123 http://localhost:4004/drug/DrugBusinessEnterprises
```

**预期结果**: 返回企业数据列表

### 测试 3: 使用 user 账号

**cURL**:
```bash
curl -u user:user123 http://localhost:4004/drug/DrugBusinessEnterprises
```

**预期结果**: 返回企业数据列表

### 测试 4: 错误的密码

**cURL**:
```bash
curl -u admin:wrongpassword http://localhost:4004/drug/DrugBusinessEnterprises
```

**预期结果**: `Unauthorized` 或 `401`

---

## 📊 Postman 测试步骤

### 步骤 1: 更新 Collection 认证

```
Drug Enterprise API (右键)
  └─ Edit
      └─ Authorization
          └─ Type: Basic Auth
              ├─ Username: admin
              └─ Password: admin123
```

### 步骤 2: 测试查询请求

1. 打开 **1. 查询所有企业**
2. 确认 Authorization: **Inherit auth from parent**
3. 点击 **Send**
4. 应该返回 `200 OK` 和数据

### 步骤 3: 测试创建请求

1. 打开 **3. 创建新企业**
2. 确认 Authorization: **Inherit auth from parent**
3. 修改 Body 中的 `socialCreditCode` 为唯一值
4. 点击 **Send**
5. 应该返回 `201 Created`

### 步骤 4: 测试不同用户

创建多个环境测试不同角色：

**环境: Admin**
```json
{
  "username": "admin",
  "password": "admin123"
}
```

**环境: User**
```json
{
  "username": "user",
  "password": "user123"
}
```

**环境: Guest**
```json
{
  "username": "guest",
  "password": "guest123"
}
```

---

## 🎯 快速命令

### 查询所有企业
```bash
curl -u admin:admin123 http://localhost:4004/drug/DrugBusinessEnterprises
```

### 查询特定字段
```bash
curl -u admin:admin123 "http://localhost:4004/drug/DrugBusinessEnterprises?\$select=enterpriseName,licenseNo"
```

### 创建新企业
```bash
curl -u admin:admin123 -X POST http://localhost:4004/drug/DrugBusinessEnterprises \
  -H "Content-Type: application/json" \
  -d '{
    "socialCreditCode": "91TEST123456789",
    "enterpriseName": "测试企业",
    "licenseNo": "测试许可证123"
  }'
```

### OData V2 查询
```bash
curl -u admin:admin123 "http://localhost:4004/odata/v2/drug/DrugBusinessEnterprises?\$format=json"
```

---

## ⚠️ 重要提示

### 1. 密码安全

这些是**测试账号**，仅用于开发环境：
- ❌ 不要在生产环境使用
- ❌ 不要提交到 Git（.cdsrc-private.json 已在 .gitignore 中）
- ✅ 生产环境使用 OAuth 2.0 或 JWT

### 2. 配置文件位置

```
.cdsrc-private.json          ← 用户配置（不提交到 Git）
package.json                 ← 认证类型配置
  └─ cds.requires.auth.kind: "basic"
```

### 3. 修改密码

编辑 `.cdsrc-private.json`:
```json
{
  "auth": {
    "passport": {
      "strategy": "mock",
      "users": {
        "admin": {
          "password": "your-new-password",
          "roles": ["admin"]
        }
      }
    }
  }
}
```

然后重启服务：
```bash
# 停止服务 (Ctrl+C)
# 重新启动
cds serve
```

---

## 🔧 故障排查

### 问题 1: 仍然返回 Unauthorized

**可能原因**:
- 用户名或密码错误
- 配置文件格式错误
- 服务未重启

**解决方案**:
1. 检查 `.cdsrc-private.json` 格式
2. 确认用户名密码正确
3. 重启服务

### 问题 2: Postman 显示 401

**检查清单**:
- [ ] Authorization Type 设置为 **Basic Auth**
- [ ] Username 和 Password 填写正确
- [ ] 没有拼写错误
- [ ] 环境变量正确设置

### 问题 3: 服务启动失败

**检查**:
```bash
# 查看详细日志
cd /home/user/projects/Delaware_AI_CAP_DEMO
cds serve --in-memory
```

---

## 📝 配置文件示例

### .cdsrc-private.json (完整示例)

```json
{
  "auth": {
    "passport": {
      "strategy": "mock",
      "users": {
        "admin": {
          "password": "admin123",
          "roles": ["admin", "Viewer", "Editor"]
        },
        "user": {
          "password": "user123",
          "roles": ["user", "Viewer"]
        },
        "guest": {
          "password": "guest123",
          "roles": ["guest"]
        }
      }
    }
  }
}
```

### package.json (认证配置部分)

```json
{
  "cds": {
    "requires": {
      "auth": {
        "kind": "basic"
      }
    }
  }
}
```

---

## 📚 相关文档

- [认证配置指南](./AUTHENTICATION_GUIDE.md)
- [Postman 快速开始](./POSTMAN_QUICKSTART.md)
- [Postman 认证设置](./POSTMAN_AUTH_SETUP.md)
- [API 使用指南](./API_GUIDE.md)

---

## ✅ 快速检查清单

在 Postman 中测试前：

- [x] 服务已启动并显示 `kind: 'basic'`
- [x] 知道用户名和密码
- [x] Postman Authorization 设置为 Basic Auth
- [x] 用户名密码已填写
- [x] 点击 Send 测试

---

**当前可用账号**:
- 👤 admin / admin123 (管理员)
- 👤 user / user123 (普通用户)
- 👤 guest / guest123 (访客)

**开始测试**: 在 Postman 中使用上述任一账号！🚀
