package customer.delaware_ai_cap_demo;

import cds.gen.drugservice.DrugBusinessEnterprises;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;
import java.util.Arrays;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

/**
 * 证照校验逻辑单元测试
 * Unit tests for license validity check logic in DrugServiceHandler
 */
class DrugServiceHandlerTest {

    private final DrugServiceHandler handler = new DrugServiceHandler();

    /**
     * 测试1：validUntilDate 早于今天 → isCheck = "X"（证照已过期）
     */
    @Test
    void testExpiredLicense_shouldSetIsCheckToX() {
        DrugBusinessEnterprises drug = DrugBusinessEnterprises.create();
        drug.setValidUntilDate(LocalDate.now().minusDays(1)); // 昨天，已过期

        handler.afterReadDrugBusinessEnterprises(List.of(drug));

        assertEquals("X", drug.getIsCheck(), "过期证照应返回 isCheck='X'");
    }

    /**
     * 测试2：validUntilDate 等于今天 → isCheck = ""（当天仍有效）
     */
    @Test
    void testLicenseExpiringToday_shouldSetIsCheckToEmpty() {
        DrugBusinessEnterprises drug = DrugBusinessEnterprises.create();
        drug.setValidUntilDate(LocalDate.now()); // 今天，未过期

        handler.afterReadDrugBusinessEnterprises(List.of(drug));

        assertEquals("", drug.getIsCheck(), "今天到期的证照应返回 isCheck=''");
    }

    /**
     * 测试3：validUntilDate 晚于今天 → isCheck = ""（证照有效）
     */
    @Test
    void testValidLicense_shouldSetIsCheckToEmpty() {
        DrugBusinessEnterprises drug = DrugBusinessEnterprises.create();
        drug.setValidUntilDate(LocalDate.now().plusDays(30)); // 30天后，有效

        handler.afterReadDrugBusinessEnterprises(List.of(drug));

        assertEquals("", drug.getIsCheck(), "有效证照应返回 isCheck=''");
    }

    /**
     * 测试4：validUntilDate 为 null → isCheck = ""（无日期视为有效）
     */
    @Test
    void testNullValidUntilDate_shouldSetIsCheckToEmpty() {
        DrugBusinessEnterprises drug = DrugBusinessEnterprises.create();
        drug.setValidUntilDate(null);

        handler.afterReadDrugBusinessEnterprises(List.of(drug));

        assertEquals("", drug.getIsCheck(), "无截止日期的证照应返回 isCheck=''");
    }

    /**
     * 测试5：批量记录混合情况
     */
    @Test
    void testBatchRecords_mixedExpiredAndValid() {
        DrugBusinessEnterprises expired = DrugBusinessEnterprises.create();
        expired.setValidUntilDate(LocalDate.of(2020, 1, 1)); // 明显过期

        DrugBusinessEnterprises valid = DrugBusinessEnterprises.create();
        valid.setValidUntilDate(LocalDate.of(2099, 12, 31)); // 长期有效

        DrugBusinessEnterprises noDate = DrugBusinessEnterprises.create();
        noDate.setValidUntilDate(null);

        handler.afterReadDrugBusinessEnterprises(Arrays.asList(expired, valid, noDate));

        assertEquals("X", expired.getIsCheck(), "2020年到期的证照应为 'X'");
        assertEquals("",  valid.getIsCheck(),   "2099年到期的证照应为 ''");
        assertEquals("",  noDate.getIsCheck(),   "无日期的证照应为 ''");
    }
}
