import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// CORS headers
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

// ============================================================
// 时尚趋势知识库（定期更新）
// ============================================================
const FASHION_TRENDS_2025_2026 = `
## 2025-2026 核心时尚趋势

### 主流风格
1. **Clean Fit（干净合身）**: 简约不简单，注重版型和面料质感。基础款 + 高级面料，中性色调为主。
2. **Quiet Luxury（静奢风）**: 低调奢华，无大Logo，以极致面料和剪裁体现品质。羊绒、丝绸、精细羊毛。
3. **新中式（New Chinese Style）**: 传统中式元素现代化，盘扣、立领、水墨印花与现代剪裁结合。
4. **多巴胺穿搭（Dopamine Dressing）**: 高饱和度的亮色搭配，用色彩传递快乐情绪。
5. **Gorpcore（户外机能风）**: 功能性户外装备融入日常穿搭，冲锋衣、工装裤、徒步鞋。
6. **Office Siren（办公室海妖）**: 打破传统办公室着装，修身剪裁+个性配饰，展现女性力量。

### 色彩趋势
- **2026春夏**: 柔和的黄油黄、清新薄荷绿、温暖陶土色、经典海军蓝
- **2026秋冬**: 深邃酒红、雾霾蓝、驼色、炭灰色
- **永恒色**: 黑、白、灰、米、卡其 — 永远安全的选择

### 搭配法则
1. **三色原则**: 一套搭配不超过3个主色，配饰可点缀
2. **廓形对比**: 上紧下松 或 上松下紧，避免全身宽松或全身紧身
3. **层次感**: 内搭+中间层+外套，材质从薄到厚
4. **场合适配**: 
   - 通勤：简约利落，避免过于花哨
   - 会议：偏正式，深色系更显专业
   - 约会：展现个人风格，可适当露肤或亮色点缀
   - 休闲：舒适自在，材质柔软
   - 运动：功能性优先，透气速干面料
5. **季节面料**:
   - 春夏：棉、麻、丝、薄针织
   - 秋冬：羊毛、羊绒、厚棉、羽绒、皮革
`;

// ============================================================
// 请求/响应类型定义
// ============================================================
interface WardrobeItem {
  id: string;
  category: string;
  sub_category: string;
  primary_color: string;
  colors: string[];
  material: string | null;
  style_tags: string[];
  seasons: string[];
  occasions: string[];
}

interface RecommendRequest {
  userId: string;
  occasion: string;
  weather: {
    temperature: number;
    condition: string;
    humidity: number;
    city: string;
  };
  count?: number;
}

interface RecommendItem {
  itemIDs: string[];
  reason: string;
  score: number;
}

// ============================================================
// 主处理函数
// ============================================================
Deno.serve(async (req: Request) => {
  // 处理 CORS 预检
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return new Response(
      JSON.stringify({ error: "仅支持 POST 请求" }),
      { status: 405, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }

  try {
    const body: RecommendRequest = await req.json();
    const { userId, occasion, weather, count = 3 } = body;

    if (!userId || !occasion) {
      return new Response(
        JSON.stringify({ error: "缺少必要参数 userId 或 occasion" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 用 service_role 创建 Supabase 客户端（绕过 RLS）
    const supabaseAdmin = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    // 1. 查询用户的衣柜
    const { data: clothingItems, error: dbError } = await supabaseAdmin
      .from("clothing_items")
      .select("*")
      .eq("user_id", userId)
      .order("created_at", { ascending: false });

    if (dbError) {
      throw new Error(`数据库查询失败: ${dbError.message}`);
    }

    if (!clothingItems || clothingItems.length < 3) {
      return new Response(
        JSON.stringify({
          recommendations: [],
          message: "衣柜衣物不足，请至少添加3件衣物后再获取推荐",
        }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 2. 简化衣柜数据用于 prompt
    const simplifiedItems: WardrobeItem[] = clothingItems.map((item: any) => ({
      id: item.id,
      category: item.category_id || "未分类",
      sub_category: item.style_tags?.[0] || item.sub_category_id || "",
      primary_color: item.colors?.[0] || "",
      colors: item.colors || [],
      material: item.material,
      style_tags: item.style_tags || [],
      seasons: item.seasons || [],
      occasions: item.occasions || [],
    }));

    // 3. 构建 Prompt
    const systemPrompt = `你是一位资深时尚造型师，精通色彩搭配、场合适配和最新流行趋势。你需要根据用户的衣柜、天气、场景，生成专业的穿搭推荐。

${FASHION_TRENDS_2025_2026}

## 输出要求
你必须在思考后输出严格的 JSON 格式，不要有任何其他文字：

\`\`\`json
{
  "recommendations": [
    {
      "itemIDs": ["item-uuid-1", "item-uuid-2", "item-uuid-3"],
      "reason": "推荐理由，80字以内，包含风格、色彩、场合适配说明",
      "score": 95
    }
  ]
}
\`\`\`

## 搭配规则
- 每套推荐必须包含上装+下装（或连衣裙），可选外套、鞋、配饰
- 至少2件，最多6件
- 只能从提供的衣柜中选择，itemIDs 必须来自衣柜列表
- score 为推荐度评分 1-100
- 优先推荐符合季节和场景的衣物
- 色彩搭配要和谐（同色系/互补色/中性色搭配）`;

    const userMessage = `## 今日天气
${weather.city} ${weather.condition}，温度 ${weather.temperature}°C，湿度 ${weather.humidity}%

## 今日场景
${occasion}

## 我的衣柜（请从以下衣物中选择搭配）
\`\`\`json
${JSON.stringify(simplifiedItems, null, 2)}
\`\`\`

请为我生成 ${count} 套穿搭推荐，考虑今日天气和场景。直接输出 JSON，不要任何解释文字。`;

    // 4. 调用 DeepSeek API
    const deepseekKey = Deno.env.get("DEEPSEEK_API_KEY");
    if (!deepseekKey) {
      throw new Error("DEEPSEEK_API_KEY 未配置");
    }

    const deepseekResponse = await fetch("https://api.deepseek.com/v1/chat/completions", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Authorization": `Bearer ${deepseekKey}`,
      },
      body: JSON.stringify({
        model: "deepseek-chat",
        messages: [
          { role: "system", content: systemPrompt },
          { role: "user", content: userMessage },
        ],
        temperature: 0.7,
        max_tokens: 2000,
      }),
    });

    if (!deepseekResponse.ok) {
      const errText = await deepseekResponse.text();
      throw new Error(`DeepSeek API 调用失败: ${deepseekResponse.status} ${errText}`);
    }

    const aiResult = await deepseekResponse.json();
    const rawContent = aiResult.choices?.[0]?.message?.content || "";

    // 5. 解析响应 JSON（处理可能的 markdown 包裹）
    let jsonStr = rawContent.trim();
    const jsonMatch = jsonStr.match(/```(?:json)?\s*([\s\S]*?)```/);
    if (jsonMatch) {
      jsonStr = jsonMatch[1].trim();
    }

    let parsed: { recommendations: RecommendItem[] };
    try {
      parsed = JSON.parse(jsonStr);
    } catch {
      throw new Error(`AI 返回无法解析: ${jsonStr.substring(0, 200)}`);
    }

    // 验证推荐的 itemIDs 都存在于衣柜
    const validIds = new Set(clothingItems.map((i: any) => i.id));
    const validRecommendations = parsed.recommendations.filter((rec) =>
      rec.itemIDs.every((id) => validIds.has(id))
    );

    // 6. 返回结果
    return new Response(
      JSON.stringify({
        recommendations: validRecommendations,
        generatedAt: new Date().toISOString(),
      }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (error: any) {
    console.error("ai-recommend error:", error.message);
    return new Response(
      JSON.stringify({ error: error.message || "内部错误" }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
