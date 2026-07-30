# SAP BTP 部署指南 - 药品经营企业管理服务

本指南将帮助您将药品经营企业管理服务部署到 SAP Business Technology Platform (BTP)。

## 📋 前置要求

### 1. SAP BTP 账号
- ✅ SAP BTP Trial 或 Enterprise 账号
- ✅ Cloud Foundry 环境已启用
- ✅ HANA Cloud 实例（或 HDI 容器）

### 2. 本地工具
```bash
# Cloud Foundry CLI
cf --version

# MTA Build Tool
mbt --version

# Node.js (18+)
node --version

# CAP CLI
cds --version
```

### 3. 安装必要工具

```bash
# 安装 Cloud Foundry CLI
# 下载: https://github.com/cloudfoundry/cli/releases

# 安装 MBT (Multi-Target Application Build Tool)
npm install -g mbt

# 安装 CAP CLI (如果还没有)
npm install -g @sap/cds-dk
```

---

## 🚀 部署步骤

### 步骤 1: 登录 SAP BTP

```bash
# 登录 Cloud Foundry
cf login

# 选择您的组织和空间
# API endpoint 示例: https://api.cf.us10.hana.ondemand.com
```

**提示输入信息**:
- Email: 您的 SAP BTP 账号
- Password: 您的密码
- Org: 选择您的组织
- Space: 选择目标空间（如 dev, test, prod）

### 步骤 2: 验证登录状态

```bash
# 查看当前目标
cf target

# 应该显示:
# api endpoint:   https://api.cf.xxx.hana.ondemand.com
# api version:    X.XX.X
# user:           your-email@example.com
# org:            your-org
# space:          your-space
```

### 步骤 3: 准备项目

```bash
cd /home/user/projects/Delaware_AI_CAP_DEMO

# 安装依赖
npm install

# 构建项目
npm run build
```

**预期输出**:
```
[cds] - build completed in XXX ms
[cds] - generated ./gen/db
[cds] - generated ./gen/srv
```

### 步骤 4: 构建 MTA 包

```bash
# 使用自定义 MTA 文件构建
mbt build -t ./mta_archives/ -f mta-drug-service.yaml

# 或使用默认 mta.yaml
# mbt build -t ./mta_archives/
```

**预期输出**:
```
[INFO] Building module "drug-enterprise-srv"...
[INFO] Building module "drug-enterprise-db-deployer"...
[INFO] Generating metadata...
[INFO] Creating MTA archive...
[INFO] Build completed: ./mta_archives/drug-enterprise-service_1.0.0.mtar
```

### 步骤 5: 部署到 BTP

```bash
# 部署 MTAR 文件
cf deploy mta_archives/drug-enterprise-service_1.0.0.mtar

# 或者使用 MTA 插件
cf bg-deploy mta_archives/drug-enterprise-service_1.0.0.mtar
```

**部署过程** (大约 5-10 分钟):
```
Uploading 1 files...
  mta_archives/drug-enterprise-service_1.0.0.mtar
OK
Deploying multi-target app archive...
Operation ID: xxxxx-xxxx-xxxx-xxxx-xxxxxxxxx
```

### 步骤 6: 监控部署进度

```bash
# 查看部署状态
cf mta-ops -i <operation-id>

# 或查看应用状态
cf apps

# 查看服务
cf services
```

### 步骤 7: 获取应用 URL

```bash
# 查看应用详情
cf app drug-enterprise-srv

# 输出包含:
# name:     drug-enterprise-srv
# routes:   drug-enterprise-srv-xxx.cfapps.xxx.hana.ondemand.com
```

**您的服务 URL**:
```
https://drug-enterprise-srv-<random>.cfapps.<region>.hana.ondemand.com
```

---

## 🔐 配置认证和授权

### 步骤 1: 访问 BTP Cockpit

1. 登录 https://cockpit.btp.cloud.sap/
2. 进入您的 Subaccount
3. 选择您的 Space

### 步骤 2: 配置角色集合

1. 导航到 **Security** → **Role Collections**
2. 找到以下角色集合（自动创建）:
   - `DrugEnterpriseViewer` - 查看者
   - `DrugEnterpriseEditor` - 编辑者
   - `DrugEnterpriseAdmin` - 管理员

### 步骤 3: 分配用户到角色

1. 点击角色集合（如 `DrugEnterpriseEditor`）
2. 点击 **Edit**
3. 在 **Users** 部分添加用户
4. 输入用户邮箱
5. 选择 Identity Provider
6. 点击 **Save**

---

## 🧪 测试部署的服务

### 方法 1: 浏览器访问

```
https://your-app-url.cfapps.xxx.hana.ondemand.com/drug/DrugBusinessEnterprises
```

会提示登录 SAP BTP 账号。

### 方法 2: 使用 Postman

#### 配置 OAuth 2.0

1. **Type**: OAuth 2.0
2. **Grant Type**: Authorization Code
3. **Auth URL**: 
   ```
   https://<subdomain>.authentication.<region>.hana.ondemand.com/oauth/authorize
   ```
4. **Access Token URL**: 
   ```
   https://<subdomain>.authentication.<region>.hana.ondemand.com/oauth/token
   ```
5. **Client ID**: 从 BTP Cockpit → XSUAA 服务实例获取
6. **Client Secret**: 从 BTP Cockpit → XSUAA 服务实例获取
7. **Scope**: `openid`

#### 获取 Client ID 和 Secret

```bash
# 创建服务密钥
cf create-service-key drug-enterprise-auth my-key

# 查看密钥
cf service-key drug-enterprise-auth my-key
```

输出包含:
```json
{
  "clientid": "sb-drug-enterprise-xxx",
  "clientsecret": "xxx",
  "url": "https://xxx.authentication.xxx.hana.ondemand.com",
  "xsappname": "drug-enterprise-xxx"
}
```

### 方法 3: 使用 cURL

```bash
# 1. 获取 Access Token
TOKEN=$(cf oauth-token | awk '{print $2}')

# 2. 调用 API
curl -H "Authorization: Bearer $TOKEN" \
  https://your-app-url.cfapps.xxx.hana.ondemand.com/drug/DrugBusinessEnterprises
```

---

## 📊 查看日志和监控

### 查看应用日志

```bash
# 实时查看日志
cf logs drug-enterprise-srv

# 查看最近的日志
cf logs drug-enterprise-srv --recent

# 过滤特定类型的日志
cf logs drug-enterprise-srv --recent | grep ERROR
```

### 查看应用状态

```bash
# 应用信息
cf app drug-enterprise-srv

# 应用事件
cf events drug-enterprise-srv

# 应用环境变量
cf env drug-enterprise-srv
```

### 访问 BTP Cockpit 监控

1. 登录 BTP Cockpit
2. 进入您的 Space
3. 点击应用名称
4. 查看:
   - **Logs** - 日志
   - **Metrics** - 指标（CPU, Memory）
   - **Events** - 事件历史

---

## 🔄 更新已部署的应用

### 方法 1: 增量部署

```bash
# 1. 修改代码
# 2. 重新构建
npm run build

# 3. 构建新的 MTAR
mbt build -t ./mta_archives/ -f mta-drug-service.yaml

# 4. 部署更新
cf deploy mta_archives/drug-enterprise-service_1.0.0.mtar
```

### 方法 2: 蓝绿部署

```bash
# 使用蓝绿部署（零停机）
cf bg-deploy mta_archives/drug-enterprise-service_1.0.0.mtar
```

### 方法 3: 仅更新应用代码

```bash
# 如果只修改了应用代码，不涉及服务变更
cd gen/srv
cf push drug-enterprise-srv
```

---

## 🛠️ 故障排查

### 问题 1: 构建失败

**错误**: `npm install` 失败

**解决**:
```bash
# 清理并重新安装
rm -rf node_modules package-lock.json
npm install
```

### 问题 2: 部署失败

**错误**: `Insufficient resources`

**解决**:
```bash
# 检查配额
cf quotas

# 减少内存分配（编辑 mta-drug-service.yaml）
memory: 256M  # 从 512M 减少
```

### 问题 3: 数据库连接失败

**错误**: `Cannot connect to HANA`

**解决**:
```bash
# 检查 HANA 服务状态
cf services

# 检查服务绑定
cf env drug-enterprise-srv | grep VCAP_SERVICES

# 重新绑定服务
cf bind-service drug-enterprise-srv drug-enterprise-db
cf restage drug-enterprise-srv
```

### 问题 4: 认证失败

**错误**: `401 Unauthorized`

**解决**:
1. 检查用户是否分配了角色
2. 检查 XSUAA 服务配置
3. 清除浏览器缓存和 Cookie
4. 重新登录

### 问题 5: 应用崩溃

**查看日志**:
```bash
cf logs drug-enterprise-srv --recent

# 查找错误信息
cf logs drug-enterprise-srv --recent | grep -i error
```

**常见原因**:
- 内存不足 → 增加内存配额
- 依赖缺失 → 检查 package.json
- 端口冲突 → 使用 `process.env.PORT`

---

## 📝 环境配置

### 开发环境 vs 生产环境

| 配置项 | 开发环境 | BTP 生产环境 |
|--------|----------|--------------|
| 数据库 | SQLite | HANA Cloud |
| 认证 | Basic Auth | XSUAA (OAuth 2.0) |
| 端口 | 4004 | $PORT (动态) |
| 日志 | Console | Cloud Logging |

### 环境变量

BTP 自动注入的环境变量:
```javascript
// 在代码中访问
process.env.PORT           // 应用端口
process.env.VCAP_SERVICES  // 绑定的服务
process.env.VCAP_APPLICATION // 应用信息
```

---

## 🔒 安全最佳实践

### 1. 使用 XSUAA 认证

生产环境**必须**使用 XSUAA，不要使用 Basic Auth:

```json
{
  "cds": {
    "requires": {
      "[production]": {
        "auth": {
          "kind": "xsuaa"
        }
      }
    }
  }
}
```

### 2. 配置角色和权限

在 `srv/drug-service.cds` 中添加授权注解:

```cds
service DrugService @(requires: 'authenticated-user') {
  
  entity DrugBusinessEnterprises @(restrict: [
    { grant: 'READ', to: 'Viewer' },
    { grant: ['READ', 'WRITE'], to: 'Editor' },
    { grant: '*', to: 'Administrator' }
  ]) as projection on db.DrugBusinessEnterprise;
  
}
```

### 3. 使用 HTTPS

BTP 自动提供 HTTPS，确保所有 API 调用使用 `https://`。

### 4. 密钥管理

不要在代码中硬编码密钥，使用:
- 环境变量
- BTP Credential Store
- Service Keys

---

## 📚 相关资源

### SAP 官方文档
- [CAP on Cloud Foundry](https://cap.cloud.sap/docs/guides/deployment/to-cf)
- [SAP BTP Cloud Foundry](https://help.sap.com/docs/BTP/65de2977205c403bbc107264b8eccf4b/9c7092c7b7ae4d49bc8ae35fdd0e0b18.html)
- [XSUAA Configuration](https://help.sap.com/docs/BTP/65de2977205c403bbc107264b8eccf4b/3bfb120045694e21bfadb1344a693d1f.html)

### 工具和 CLI
- [Cloud Foundry CLI](https://docs.cloudfoundry.org/cf-cli/)
- [MBT - Multi-Target Application Build Tool](https://sap.github.io/cloud-mta-build-tool/)

---

## ✅ 部署检查清单

在部署前确认:

- [ ] 已登录 Cloud Foundry (`cf login`)
- [ ] 已安装所有依赖 (`npm install`)
- [ ] 已构建项目 (`npm run build`)
- [ ] 已创建 MTA 包 (`mbt build`)
- [ ] xs-security.json 配置正确
- [ ] mta-drug-service.yaml 配置正确
- [ ] 有足够的配额（内存、实例）

部署后确认:

- [ ] 应用状态为 `running` (`cf apps`)
- [ ] 服务已创建 (`cf services`)
- [ ] 可以访问应用 URL
- [ ] 用户已分配角色
- [ ] API 调用返回正确数据

---

## 🎯 快速命令参考

```bash
# 登录
cf login

# 构建
npm run build
mbt build -t ./mta_archives/ -f mta-drug-service.yaml

# 部署
cf deploy mta_archives/drug-enterprise-service_1.0.0.mtar

# 查看状态
cf apps
cf services
cf logs drug-enterprise-srv --recent

# 获取服务 URL
cf app drug-enterprise-srv | grep routes

# 创建服务密钥
cf create-service-key drug-enterprise-auth my-key
cf service-key drug-enterprise-auth my-key
```

---

## 📞 获取帮助

- **SAP Community**: https://community.sap.com/
- **CAP Documentation**: https://cap.cloud.sap/docs/
- **BTP Help Portal**: https://help.sap.com/docs/BTP

---

**祝部署顺利！** 🚀

如有问题，请查看日志或联系 SAP 支持。
