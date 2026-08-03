namespace com.drug.management;

using { cuid, managed } from '@sap/cds/common';

/**
 * 药品经营企业基础信息表(GSP合规)
 * Drug Business Enterprise Information (GSP Compliance)
 */
entity DrugBusinessEnterprise : cuid, managed {
  // 企业基本信息
  key socialCreditCode          : String(50) not null @title: '统一社会信用代码';
  enterpriseName            : String(255) not null @title: '企业名称' @description: '主体企业全称';
  
  registerAddress           : String(500) @title: '工商注册地址' @default: '';
  legalRepresentative       : String(100) @title: '法定代表人' @description: '企业法人' @default: '';
  
  // 经营负责人信息
  enterprisePrincipal       : String(100) @title: '经营负责人' @default: '';
  qualityPrincipal          : String(100) @title: 'GSP质量负责人' @default: '';
  
  // 经营场所信息
  warehouseAddress          : String(500) @title: '药品仓储地址' @default: '';
  businessMode              : String(100) @title: '经营方式' @description: '批发/零售/连锁等' @default: '';
  businessScope             : LargeString @title: '药品经营品类经营范围';
  
  // 许可证信息
  licenseNo                 : String(100) not null @title: '药品经营许可证编号';
  issueAuthority            : String(200) @title: '许可证发证药监机关' @default: '';
  signPerson                : String(100) @title: '证书签发经办人' @default: '';
  issueDate                 : Date @title: '许可证签发日期';
  validUntilDate            : Date @title: '许可证有效期截止日期';
  
  // 监管信息
  dailySupervisionOrg       : String(200) @title: '属地日常监管药监局机构' @default: '';
  complaintPhone            : String(50) @title: '监管投诉举报电话' @default: '';

  // 证照校验结果（虚拟字段，不持久化）
  virtual isCheck           : String(1) @title: '证照校验结果';
}
