import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { generateImage } from "../_shared/dashscope.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

interface OutfitImageRequest {
  items: Array<{
    category: string;
    subCategory: string;
    color: string;
    material?: string;
    style?: string;
  }>;
  occasion: string;
  style?: string;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "仅支持 POST" }), {
      status: 405,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  try {
    const dashscopeKey = Deno.env.get("DASHSCOPE_API_KEY");
    if (!dashscopeKey) throw new Error("DASHSCOPE_API_KEY 未配置");

    const body: OutfitImageRequest = await req.json();
    const { items, occasion, style } = body;

    // 构建穿搭描述
    const itemDescs = items.map((item) => {
      let desc = `${item.color}${item.subCategory || item.category}`;
      if (item.material) desc += `（${item.material}）`;
      return desc;
    });

    const outfitDesc = itemDescs.join("，搭配");

    let prompt = `一位亚洲时尚模特身穿${outfitDesc}，${occasion}场景`;
    if (style) prompt += `，${style}风格`;
    prompt +=
      "，全身照，时尚大片风格，自然光线，高清摄影，服装细节清晰可见，人物自然站立姿态";

    // 调用通义万相
    const { data: imageData } = await generateImage(dashscopeKey, {
      prompt,
      size: "1024*1024",
      n: 1,
      style: "<photography>",
    });

    // 上传到 Supabase Storage
    const supabaseAdmin = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    const fileName = `outfit_${Date.now()}_${crypto.randomUUID().slice(0, 8)}.png`;

    const { error: uploadError } = await supabaseAdmin.storage
      .from("outfit-photos")
      .upload(fileName, imageData, {
        contentType: "image/png",
        upsert: false,
      });

    if (uploadError) throw new Error(`上传失败: ${uploadError.message}`);

    const { data: publicUrl } = supabaseAdmin.storage
      .from("outfit-photos")
      .getPublicUrl(fileName);

    return new Response(
      JSON.stringify({
        imageUrl: publicUrl.publicUrl,
        generatedAt: new Date().toISOString(),
      }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (error: any) {
    console.error("ai-outfit-image error:", error.message);
    return new Response(
      JSON.stringify({ error: error.message }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
