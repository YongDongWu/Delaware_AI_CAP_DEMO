const cds = require('@sap/cds');
const odataV2Adapter = require('@cap-js-community/odata-v2-adapter');

cds.on('bootstrap', (app) => {
  // 添加 OData V2 适配器 - 默认配置
  // V2 服务将在 /v2 路径下可用
  app.use(odataV2Adapter());
});

module.exports = cds.server;
