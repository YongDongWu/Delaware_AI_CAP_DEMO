# 认证配置指南 - 药品经营企业服务

## 🔐 当前认证状态

### 开发环境（当前）

**认证模式**: Mock Authentication（模拟认证）

**特点**:
- ✅ 无需账号密码
- ✅ 所有请求自动通过
- ✅ 用户标识为 "anonymous"
- ✅ 适合开发和测试

**服务日志显示**:
```
[cds] - using auth strategy { kind: 'mocked' }
```

### 在 Postman 中配置

#### 方式一：无需认证（推荐 - 当前环境）

1. 打开任意请求
2. 点击 **Authorization** 标签页
3. Type 选择 **No Auth**
4. 点击 **Send** 直接测试

**这是当前环境的正确配置！**

#### 方式二：Basic Auth（生产环境准备）

虽然当前不需要，但这里提供生产环境的配置方法：

**在 Postman 中配置**:
1. 打开请求
2. 点击 **Authorization** 标签页
3. Type 选择 **Basic Auth**
4. 输入用户名和密码（见下方）

---

## 📋 不同环境的认证配置

### 1. 本地开发环境（当前）

**认证类型**: Mock / No Auth

**配置**:
```
认证: 无需配置
用户名: 不需要
密码: 不需要
```

**Postman 设置**:
- Authorization Type: **No Auth**

**测试**:
```bash
# 直接访问，无需认证
curl http://localhost:4004/drug/DrugBusinessEnterprises
```

---

### 2. 启用 Basic Auth（可选配置）

如果您想在本地测试 Basic Auth，可以按以下步骤配置：

#### 步骤 1: 创建用户配置文件

创建文件 `.cdsrc-private.json`:

```json
{
  "auth": {
    "passport": {
      "strategy": "mock",
      "users": {
        "admin": {
          "password": "admin123",
          "roles": ["admin"]
        },
        "user": {
          "password": "user123",
          "roles": ["user"]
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

#### 步骤 2: 修改 package.json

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

#### 步骤 3: 重启服务

```bash
npm start
```

#### 步骤 4: 在 Postman 中配置

**Collection 级别配置（推荐）**:
1. 右键点击 **Drug Enterprise API** 集合
2. 选择 **Edit**
3. 点击 **Authorization** 标签页
4. Type 选择 **Basic Auth**
5. 输入:
   - Username: `admin`
   - Password: `admin123`
6. 点击 **Update**

**单个请求配置**:
1. 打开任意请求
2. 点击 **Authorization** 标签页
3. Type 选择 **Basic Auth**
4. 输入用户名和密码

**测试**:
```bash
curl -u admin:admin123 http://localhost:4004/drug/DrugBusinessEnterprises
```

---

### 3. SAP BTP 环境（生产）

#### XSUAA 认证

**认证类型**: OAuth 2.0 / JWT

**配置文件** (`xs-security.json`):
```json
{
  "xsappname": "drug-enterprise-app",
  "tenant-mode": "dedicated",
  "scopes": [
    {
      "name": "$XSAPPNAME.Read",
      "description": "Read access"
    },
    {
      "name": "$XSAPPNAME.Write",
      "description": "Write access"
    }
  ],
  "role-templates": [
    {
      "name": "Viewer",
      "description": "View drug enterprise data",
      "scope-references": ["$XSAPPNAME.Read"]
    },
    {
      "name": "Editor",
      "description": "Edit drug enterprise data",
      "scope-references": ["$XSAPPNAME.Read", "$XSAPPNAME.Write"]
    }
  ]
}
```

**在 Postman 中配置 OAuth 2.0**:

1. Type 选择 **OAuth 2.0**
2. 配置参数:
   - **Grant Type**: Authorization Code
   - **Auth URL**: `https://<subdomain>.authentication.<region>.hana.ondemand.com/oauth/authorize`
   - **Access Token URL**: `https://<subdomain>.authentication.<region>.hana.ondemand.com/oauth/token`
   - **Client ID**: 从 BTP 获取
   - **Client Secret**: 从 BTP 获取
   - **Scope**: `openid`

3. 点击 **Get New Access Token**
4. 登录 SAP BTP
5. 使用获取的 Token

---

## 🎯 Postman 认证配置详解

### Collection 级别认证（推荐）

**优点**: 所有请求自动继承认证配置

**步骤**:
1. 右键点击 **Drug Enterprise API** 集合
2. 选择 **Edit**
3. 点击 **Authorization** 标签页
4. 选择认证类型
5. 配置认证信息
6. 点击 **Update**

**继承设置**:
- 集合中的所有请求会自动使用这个认证配置
- 单个请求可以选择 "Inherit auth from parent" 或自定义

### 单个请求级别认证

**使用场景**: 某个请求需要不同的认证

**步骤**:
1. 打开请求
2. 点击 **Authorization** 标签页
3. Type 下拉菜单选择认证类型（不选 Inherit）
4. 配置认证信息

### 环境变量存储认证信息

**在环境中添加**:
```json
{
  "username": "admin",
  "password": "admin123",
  "token": "your-jwt-token-here"
}
```

**在 Postman 中使用**:
- Username: `{{username}}`
- Password: `{{password}}`
- Token: `{{token}}`

---

## 🔍 当前环境测试

### 验证当前认证模式

运行以下命令查看服务日志：

```bash
cd /home/user/projects/Delaware_AI_CAP_DEMO
npm start
```

查找日志中的这一行：
```
[cds] - using auth strategy { kind: 'mocked' }
```

如果看到 `'mocked'`，说明当前使用 Mock 认证，**无需配置任何认证**。

### 测试无认证访问

**方法 1: cURL**
```bash
# 直接访问，无需认证
curl http://localhost:4004/drug/DrugBusinessEnterprises
```

**方法 2: Postman**
1. Authorization Type: **No Auth**
2. 点击 **Send**
3. 应该返回 200 OK

**方法 3: 浏览器**
```
直接访问: http://localhost:4004/drug/DrugBusinessEnterprises
```

---

## 📝 推荐配置（不同场景）

### 场景 1: 本地开发测试（当前）

```
✅ Authorization: No Auth
✅ 无需用户名密码
✅ 直接发送请求
```

**Postman Collection 配置**:
```json
{
  "auth": {
    "type": "noauth"
  }
}
```

### 场景 2: 团队协作测试

**创建测试用户**:

在 `.cdsrc-private.json` 中：
```json
{
  "auth": {
    "passport": {
      "strategy": "mock",
      "users": {
        "tester1": { "password": "test123", "roles": ["tester"] },
        "tester2": { "password": "test456", "roles": ["tester"] },
        "admin": { "password": "admin123", "roles": ["admin"] }
      }
    }
  }
}
```

**在 Postman 环境中配置**:
```json
{
  "username": "tester1",
  "password": "test123"
}
```

### 场景 3: 生产环境

```
✅ Authorization: OAuth 2.0 / JWT
✅ 使用 XSUAA 服务
✅ Token 自动刷新
```

---

## 🛠️ 常见问题

### Q1: 我需要配置认证吗？

**A**: 当前开发环境**不需要**。服务使用 Mock 认证，所有请求自动通过。

### Q2: 为什么我的请求返回 401 Unauthorized？

**A**: 可能的原因：
1. 服务未启动
2. URL 错误
3. 如果启用了认证，检查用户名密码

**解决**:
```bash
# 1. 确认服务运行
curl http://localhost:4004

# 2. 检查认证模式
# 查看服务日志中的 "using auth strategy"
```

### Q3: 如何在 Postman 中保存密码？

**A**: 使用环境变量：
1. 点击右上角 **Environments**
2. 选择或创建环境
3. 添加变量:
   - `username`: `admin`
   - `password`: `admin123`
4. 在 Authorization 中使用 `{{username}}` 和 `{{password}}`

### Q4: 生产环境如何获取认证信息？

**A**: 
1. **Basic Auth**: 由系统管理员提供
2. **OAuth 2.0**: 从 SAP BTP Cockpit 获取
   - Client ID
   - Client Secret
   - Token URL
3. **JWT**: 通过登录接口获取

### Q5: 可以在 Postman 中测试不同角色吗？

**A**: 可以，配置多个环境：

**环境 1: Admin**
```json
{
  "username": "admin",
  "password": "admin123"
}
```

**环境 2: User**
```json
{
  "username": "user",
  "password": "user123"
}
```

切换环境即可测试不同角色。

---

## 🔒 安全最佳实践

### 1. 不要在代码中硬编码密码

❌ **错误**:
```javascript
pm.environment.set("password", "admin123");
```

✅ **正确**:
- 使用 Postman 环境变量
- 使用 `.cdsrc-private.json`（添加到 .gitignore）

### 2. 使用环境变量

```json
{
  "dev_username": "admin",
  "dev_password": "admin123",
  "prod_username": "{{prod_user}}",
  "prod_password": "{{prod_pass}}"
}
```

### 3. 定期更换密码

生产环境建议：
- 每 90 天更换密码
- 使用强密码
- 启用双因素认证

### 4. 使用 Token 而不是密码

生产环境优先使用：
- JWT Token
- OAuth 2.0
- API Key

---

## 📚 相关文档

- [CAP 认证文档](https://cap.cloud.sap/docs/guides/authorization)
- [SAP BTP XSUAA](https://help.sap.com/docs/BTP/65de2977205c403bbc107264b8eccf4b/6373bb7f711f4c7f8b0d5d6f0e0c8d7f.html)
- [Postman 认证指南](https://learning.postman.com/docs/sending-requests/authorization/)

---

## 🎓 快速参考

### 当前环境（开发）
```
认证类型: No Auth
用户名: 不需要
密码: 不需要
```

### 启用 Basic Auth 后
```
认证类型: Basic Auth
用户名: admin
密码: admin123
```

### 生产环境（SAP BTP）
```
认证类型: OAuth 2.0
获取方式: SAP BTP Cockpit
Token URL: https://<subdomain>.authentication.<region>.hana.ondemand.com/oauth/token
```

---

**当前建议**: 
🎯 **使用 No Auth 进行测试**，无需配置任何认证信息！

**测试命令**:
```bash
# 验证服务可访问
curl http://localhost:4004/drug/DrugBusinessEnterprises
```

如果需要启用认证，请参考上面的"启用 Basic Auth"部分。
