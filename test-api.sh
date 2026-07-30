#!/bin/bash

# 药品经营企业服务 API 测试脚本
# 使用方法: ./test-api.sh

BASE_URL="http://localhost:4004"
V4_ENDPOINT="$BASE_URL/drug/DrugBusinessEnterprises"
V2_ENDPOINT="$BASE_URL/odata/v2/drug/DrugBusinessEnterprises"

echo "================================"
echo "药品经营企业服务 API 测试"
echo "================================"
echo ""

# 检查服务是否运行
echo "1. 检查服务状态..."
if curl -s "$BASE_URL" > /dev/null; then
    echo "✅ 服务运行正常"
else
    echo "❌ 服务未运行，请先启动服务: npm start"
    exit 1
fi
echo ""

# 测试 OData V4 查询
echo "2. 测试 OData V4 查询所有记录..."
MASKED_ETHNICITY_OR_RACE_4_COUNT=$(curl -s "$V4_ENDPOINT" | python3 -c "import sys, json; data = json.load(sys.stdin); print(len(data.get('value', [])))" 2>/dev/null)
if [ ! -z "$MASKED_ETHNICITY_OR_RACE_4_COUNT" ]; then
    echo "✅ OData V4 查询成功，返回 $MASKED_ETHNICITY_OR_RACE_4_COUNT 条记录"
else
    echo "❌ OData V4 查询失败"
fi
echo ""

# 测试 OData V2 查询
echo "3. 测试 OData V2 查询所有记录..."
V2_COUNT=$(curl -s "$V2_ENDPOINT?\$format=json" | python3 -c "import sys, json; data = json.load(sys.stdin); print(len(data.get('d', {}).get('results', [])))" 2>/dev/null)
if [ ! -z "$V2_COUNT" ]; then
    echo "✅ OData V2 查询成功，返回 $V2_COUNT 条记录"
else
    echo "❌ OData V2 查询失败"
fi
echo ""

# 测试创建记录
echo "4. 测试 OData V4 创建记录..."
RANDOM_CODE="91TEST$(date +%s)"
CREATE_DATA=$(cat <<EOF
{
  "socialCreditCode": "$RANDOM_CODE",
  "enterpriseName": "测试企业_$(date +%H%M%S)",
  "licenseNo": "测试许可证_$(date +%H%M%S)",
  "businessMode": "批发",
  "registerAddress": "测试地址"
}
EOF
)

CREATE_RESPONSE=$(curl -s -X POST "$V4_ENDPOINT" \
  -H "Content-Type: application/json" \
  -d "$CREATE_DATA")

CREATE_ID=$(echo "$CREATE_RESPONSE" | python3 -c "import sys, json; data = json.load(sys.stdin); print(data.get('ID', ''))" 2>/dev/null)

if [ ! -z "$CREATE_ID" ]; then
    echo "✅ 创建成功，ID: $CREATE_ID"
    CREATED_CODE="$RANDOM_CODE"
else
    echo "❌ 创建失败"
    CREATED_CODE=""
fi
echo ""

# 测试查询单条记录
if [ ! -z "$CREATED_CODE" ]; then
    echo "5. 测试查询单条记录..."
    SINGLE_RECORD=$(curl -s "$V4_ENDPOINT('$CREATED_CODE')")
    SINGLE_NAME=$(echo "$SINGLE_RECORD" | python3 -c "import sys, json; data = json.load(sys.stdin); print(data.get('enterpriseName', ''))" 2>/dev/null)
    
    if [ ! -z "$SINGLE_NAME" ]; then
        echo "✅ 查询单条记录成功: $SINGLE_NAME"
    else
        echo "❌ 查询单条记录失败"
    fi
    echo ""
fi

# 测试更新记录
if [ ! -z "$CREATED_CODE" ]; then
    echo "6. 测试更新记录..."
    UPDATE_DATA='{"complaintPhone": "12345-TEST"}'
    UPDATE_RESPONSE=$(curl -s -X PATCH "$V4_ENDPOINT('$CREATED_CODE')" \
      -H "Content-Type: application/json" \
      -d "$UPDATE_DATA")
    
    # 验证更新
    UPDATED_PHONE=$(curl -s "$V4_ENDPOINT('$CREATED_CODE')" | python3 -c "import sys, json; data = json.load(sys.stdin); print(data.get('complaintPhone', ''))" 2>/dev/null)
    
    if [ "$UPDATED_PHONE" = "12345-TEST" ]; then
        echo "✅ 更新成功"
    else
        echo "❌ 更新失败"
    fi
    echo ""
fi

# 测试删除记录
if [ ! -z "$CREATED_CODE" ]; then
    echo "7. 测试删除记录..."
    DELETE_RESPONSE=$(curl -s -X DELETE "$V4_ENDPOINT('$CREATED_CODE')" -w "%{http_code}")
    
    if [[ "$DELETE_RESPONSE" == *"204"* ]] || [[ "$DELETE_RESPONSE" == *"200"* ]]; then
        echo "✅ 删除成功"
    else
        echo "❌ 删除失败"
    fi
    echo ""
fi

# 测试查询选项
echo "8. 测试 OData 查询选项..."

# $select
echo "  - 测试 \$select..."
SELECT_RESULT=$(curl -s "$V4_ENDPOINT?\$select=enterpriseName,licenseNo" | python3 -c "import sys, json; data = json.load(sys.stdin); print('OK' if len(data.get('value', [])) > 0 else 'FAIL')" 2>/dev/null)
if [ "$SELECT_RESULT" = "OK" ]; then
    echo "    ✅ \$select 测试通过"
else
    echo "    ❌ \$select 测试失败"
fi

# $filter
echo "  - 测试 \$filter..."
FILTER_RESULT=$(curl -s "$V4_ENDPOINT?\$filter=businessMode%20eq%20'批发'" | python3 -c "import sys, json; data = json.load(sys.stdin); print('OK' if 'value' in data else 'FAIL')" 2>/dev/null)
if [ "$FILTER_RESULT" = "OK" ]; then
    echo "    ✅ \$filter 测试通过"
else
    echo "    ❌ \$filter 测试失败"
fi

# $top
echo "  - 测试 \$top..."
TOP_RESULT=$(curl -s "$V4_ENDPOINT?\$top=2" | python3 -c "import sys, json; data = json.load(sys.stdin); print('OK' if len(data.get('value', [])) <= 2 else 'FAIL')" 2>/dev/null)
if [ "$TOP_RESULT" = "OK" ]; then
    echo "    ✅ \$top 测试通过"
else
    echo "    ❌ \$top 测试失败"
fi

# $orderby
echo "  - 测试 \$orderby..."
ORDER_RESULT=$(curl -s "$V4_ENDPOINT?\$orderby=createdAt%20desc" | python3 -c "import sys, json; data = json.load(sys.stdin); print('OK' if 'value' in data else 'FAIL')" 2>/dev/null)
if [ "$ORDER_RESULT" = "OK" ]; then
    echo "    ✅ \$orderby 测试通过"
else
    echo "    ❌ \$orderby 测试失败"
fi

echo ""
echo "================================"
echo "测试完成！"
echo "================================"
echo ""
echo "查看详细文档:"
echo "  - API 使用指南: ./API_GUIDE.md"
echo "  - 测试报告: ./TEST_REPORT.md"
echo "  - 项目说明: ./README.md"
echo ""
