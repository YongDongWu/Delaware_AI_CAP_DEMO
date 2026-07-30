# Postman 认证配置 - 快速说明

## ⚡ 重要提示

### 当前开发环境：**无需认证**

✅ **您不需要配置任何用户名或密码！**

当前服务使用 **Mock 认证模式**，所有请求自动通过。

---

## 🔧 Postman 配置步骤

### 方式一：Collection 级别配置（推荐）

1. 在 Postman 左侧，右键点击 **Drug Enterprise API** 集合
2. 选择 **Edit**
3. 点击 **Authorization** 标签页
4. **Type** 下拉菜单选择 **No Auth**
5. 点击 **Update**

✅ 完成！所有请求现在都可以直接使用。

### 方式二：单个请求配置

如果某些请求显示需要认证：

1. 打开该请求
2. 点击 **Authorization** 标签页
3. **Type** 选择 **Inherit auth from parent** 或 **No Auth**
4. 点击 **Send**

---

## 🎯 快速测试

### 1. 测试服务是否可访问

在终端运行：
```bash
curl http://localhost:4004/drug/DrugBusinessEnterprises
```

如果返回 JSON 数据，说明服务正常，无需认证。

### 2. 在 Postman 中测试

1. 打开 **1. 查询所有企业** 请求
2. 确认 **Authorization** 为 **No Auth** 或 **Inherit auth from parent**
3. 点击 **Send**
4. 应该返回 `200 OK` 和企业数据

---

## ❓ 常见问题

### Q: 为什么不需要用户名密码？

**A**: 当前是开发环境，服务配置为 Mock 认证模式。服务启动日志显示：
```
[cds] - using auth strategy { kind: 'mocked' }
```

这意味着所有请求都会自动通过，用户标识为 "anonymous"。

### Q: 如果我想测试真实认证怎么办？

**A**: 查看 [认证配置指南](./AUTHENTICATION_GUIDE.md) 了解如何启用 Basic Auth。

简单步骤：
1. 创建 `.cdsrc-private.json` 文件
2. 配置测试用户和密码
3. 修改 `package.json` 中的认证配置
4. 重启服务
5. 在 Postman 中配置 Basic Auth

### Q: 生产环境需要什么认证？

**A**: 生产环境通常使用：
- **OAuth 2.0** (推荐)
- **JWT Token**
- **XSUAA** (SAP BTP)

详见 [认证配置指南](./AUTHENTICATION_GUIDE.md)

---

## 📋 检查清单

在开始测试前，确认：

- [x] 服务已启动 (`npm start`)
- [x] 服务运行在 http://localhost:4004
- [x] Postman 已导入集合和环境
- [x] Authorization 设置为 **No Auth**
- [x] 环境选择为 **Drug API Local**

✅ 全部确认后，就可以开始测试了！

---

## 🚀 现在开始

1. **打开** Postman
2. **选择** Drug Enterprise API 集合
3. **点击** 任意请求
4. **发送** - 无需任何认证配置！

---

## 📚 更多信息

- 📘 [Postman 快速开始](./POSTMAN_QUICKSTART.md)
- 📗 [Postman 完整指南](./POSTMAN_GUIDE.md)
- 🔐 [认证配置详解](./AUTHENTICATION_GUIDE.md)
- 📊 [API 使用指南](./API_GUIDE.md)

---

**记住**: 当前环境 = No Auth = 直接测试 = 无需密码 ✅
