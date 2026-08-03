using { com.drug.management as db } from '../db/schema';

/**
 * 药品经营企业管理服务
 * Drug Business Enterprise Management Service
 * 支持 OData V4 和 V2 (通过 /v2 路径)
 */
service DrugService @(path: '/drug') {
  
  /**
   * 药品经营企业信息
   * 支持完整的CRUD操作：查询(GET)、创建(POST)、更新(PUT/PATCH)、删除(DELETE)
   */
  @odata.draft.enabled: false
  entity DrugBusinessEnterprises as projection on db.DrugBusinessEnterprise {
    *,
    isCheck
  };
  
}
