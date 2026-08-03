package customer.delaware_ai_cap_demo;

import cds.gen.drugservice.DrugBusinessEnterprises;
import cds.gen.drugservice.DrugBusinessEnterprises_;
import cds.gen.drugservice.DrugService_;
import com.sap.cds.services.cds.CqnService;
import com.sap.cds.services.handler.EventHandler;
import com.sap.cds.services.handler.annotations.After;
import com.sap.cds.services.handler.annotations.ServiceName;
import org.springframework.stereotype.Component;

import java.time.LocalDate;
import java.util.List;

/**
 * 药品经营企业服务事件处理器
 * Drug Business Enterprise Service Event Handler
 */
@Component
@ServiceName(DrugService_.CDS_NAME)
public class DrugServiceHandler implements EventHandler {

    /**
     * 在查询 DrugBusinessEnterprises 之后，为每条记录填充 isCheck 字段
     * After reading DrugBusinessEnterprises, populate the isCheck field for each record
     */
    @After(event = CqnService.EVENT_READ, entity = DrugBusinessEnterprises_.CDS_NAME)
    public void afterReadDrugBusinessEnterprises(List<DrugBusinessEnterprises> drugList) {
        for (DrugBusinessEnterprises drug : drugList) {
            drug.setIsCheck(checkLicenseValidity(drug));
        }
    }

    /**
     * 证照有效性检查方法（单独封装）
     * License validity check method (encapsulated separately)
     *
     * 检查规则：若 validUntilDate 小于当前系统日期，则返回 "X"，否则返回 ""
     * Rule: if validUntilDate is before today, return "X", otherwise return ""
     *
     * @param drug 药品经营企业记录
     * @return "X" 表示证照已过期，"" 表示证照有效
     */
    private String checkLicenseValidity(DrugBusinessEnterprises drug) {
        LocalDate validUntilDate = drug.getValidUntilDate();
        if (validUntilDate != null && validUntilDate.isBefore(LocalDate.now())) {
            return "X";
        }
        return "";
    }
}
