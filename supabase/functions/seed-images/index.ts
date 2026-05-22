import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { generateImage } from "../_shared/dashscope.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

// 62 件种子衣物的产品图描述
const SEED_DESCRIPTIONS: Array<{ slug: string; prompt: string }> = [
  // 上衣 12
  { slug: "top_white_shirt", prompt: "一件白色棉质长袖衬衫，简约商务风格，服装产品摄影，白色背景，自然光，高清细节，时尚杂志风格" },
  { slug: "top_blue_stripe_shirt", prompt: "一件蓝色条纹棉质长袖衬衫，商务休闲风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "top_white_tee", prompt: "一件白色纯棉圆领短袖T恤，简约基础款，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "top_black_tee", prompt: "一件黑色纯棉圆领短袖T恤，简约百搭款，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "top_grey_tee", prompt: "一件灰色纯棉圆领短袖T恤，运动休闲风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "top_blue_stripe_tee", prompt: "一件蓝白条纹棉质短袖T恤，复古休闲风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "top_black_turtleneck", prompt: "一件黑色高领羊毛针织衫，优雅商务风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "top_beige_knit", prompt: "一件米色圆领羊毛针织衫，优雅甜美风格，服装产品摄影，白色背景，自然光，暖色调" },
  { slug: "top_grey_hoodie", prompt: "一件灰色棉质连帽卫衣，运动休闲风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "top_white_blouse", prompt: "一件白色丝绸雪纺女士衬衫，优雅柔美风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "top_black_polo", prompt: "一件黑色棉质Polo衫，商务休闲风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "top_denim_shirt", prompt: "一件蓝色牛仔棉质长袖衬衫，复古休闲风格，服装产品摄影，白色背景，自然光，高清细节" },
  // 下装 10
  { slug: "bottom_straight_jeans", prompt: "一条蓝色直筒牛仔裤，简约休闲风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "bottom_black_trousers", prompt: "一条黑色西裤正装长裤，商务简约风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "bottom_khaki_chinos", prompt: "一条卡其色棉质斜纹休闲裤，商务休闲风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "bottom_grey_trousers", prompt: "一条灰色羊毛西裤，优雅商务风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "bottom_black_wide", prompt: "一条黑色阔腿长裤，优雅简约风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "bottom_white_wide", prompt: "一条白色棉质阔腿长裤，优雅甜美风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "bottom_black_cargo", prompt: "一条黑色工装裤多口袋长裤，街头运动风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "bottom_denim_shorts", prompt: "一条蓝色牛仔短裤，休闲街头风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "bottom_black_shorts", prompt: "一条黑色棉质运动短裤，简约休闲风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "bottom_beige_casual", prompt: "一条米色棉质休闲长裤，简约自然风格，服装产品摄影，白色背景，自然光，高清细节" },
  // 裙装 8
  { slug: "dress_black_dress", prompt: "一件黑色中长连衣裙，优雅简约风格，服装产品摄影，白色背景，自然光，高清细节，时尚杂志风格" },
  { slug: "dress_floral_dress", prompt: "一件红白碎花短款连衣裙，甜美优雅风格，服装产品摄影，白色背景，自然光，明亮色调" },
  { slug: "dress_white_shirtdress", prompt: "一件白色棉质衬衫式连衣裙，简约商务风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "dress_black_askirt", prompt: "一条黑色棉质A字半身裙，简约优雅风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "dress_beige_pleated", prompt: "一条米色百褶中长半身裙，甜美优雅风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "dress_grey_check", prompt: "一条灰黑格纹羊毛半身裙，复古优雅风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "dress_black_pencil", prompt: "一条黑色修身包臀半身裙，优雅商务风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "dress_denim_skirt", prompt: "一条蓝色牛仔半身短裙，休闲街头风格，服装产品摄影，白色背景，自然光，高清细节" },
  // 外套 10
  { slug: "outer_khaki_trench", prompt: "一件卡其色经典双排扣风衣，优雅英伦风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "outer_black_blazer", prompt: "一件黑色羊毛单排扣西装外套，商务优雅风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "outer_grey_blazer", prompt: "一件灰色羊毛西装外套，简约商务风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "outer_denim_jacket", prompt: "一件蓝色牛仔夹克外套，休闲复古风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "outer_black_leather", prompt: "一件黑色真皮机车夹克，酷帅街头风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "outer_black_coat", prompt: "一件黑色羊毛长款大衣，优雅商务风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "outer_camel_coat", prompt: "一件驼色羊毛长款大衣，经典优雅风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "outer_black_puffer", prompt: "一件黑色短款羽绒服，简约保暖风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "outer_beige_cardigan", prompt: "一件米色羊毛针织开衫，温柔甜美风格，服装产品摄影，白色背景，自然光，暖色调" },
  { slug: "outer_black_bomber", prompt: "一件黑色飞行员棒球夹克，街头运动风格，服装产品摄影，白色背景，自然光，高清细节" },
  // 连体 2
  { slug: "jumpsuit_black", prompt: "一件黑色V领连体长裤，优雅简约风格，服装产品摄影，白色背景，自然光，高清细节，时尚杂志风格" },
  { slug: "jumpsuit_denim_dungaree", prompt: "一件蓝色牛仔背带裤，复古休闲风格，服装产品摄影，白色背景，自然光，高清细节" },
  // 鞋 8
  { slug: "shoes_white_sneakers", prompt: "一双白色皮质运动休闲鞋，简约百搭风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "shoes_black_oxford", prompt: "一双黑色正装牛津皮鞋，商务优雅风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "shoes_brown_loafers", prompt: "一双棕色皮质乐福鞋，商务休闲风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "shoes_black_heels", prompt: "一双黑色尖头细跟高跟鞋，优雅女性风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "shoes_black_boots", prompt: "一双黑色皮质切尔西短靴，休闲街头风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "shoes_beige_sandals", prompt: "一双米色皮质平底凉鞋，甜美休闲风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "shoes_black_chelsea", prompt: "一双黑色皮质切尔西靴，简约优雅风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "shoes_grey_runners", prompt: "一双灰色网面专业跑鞋，运动休闲风格，产品摄影，白色背景，自然光，高清细节" },
  // 包 6
  { slug: "bag_black_tote", prompt: "一只黑色真皮大容量托特手提包，简约商务风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "bag_brown_tote", prompt: "一只棕色真皮托特手提包，休闲商务风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "bag_black_crossbody", prompt: "一只黑色真皮斜挎小方包，简约街头风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "bag_black_backpack", prompt: "一只黑色帆布双肩背包，休闲运动风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "bag_beige_canvas", prompt: "一只米色帆布托特包，简约休闲风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "bag_black_clutch", prompt: "一只黑色真皮手拿晚宴包，优雅精致风格，产品摄影，白色背景，自然光，高清细节" },
  // 配饰 6
  { slug: "acc_grey_scarf", prompt: "一条灰色羊绒长款围巾，简约优雅风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "acc_black_sunglasses", prompt: "一副黑色经典款飞行员墨镜，简约街头风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "acc_silver_watch", prompt: "一只银色金属表带简约手表，商务优雅风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "acc_pearl_necklace", prompt: "一条白色珍珠锁骨链项链，优雅甜美风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "acc_black_cap", prompt: "一顶黑色棉质棒球帽，休闲运动风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "acc_beige_strawhat", prompt: "一顶米色草编宽檐遮阳帽，甜美度假风格，产品摄影，白色背景，自然光，暖色调" },
];

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  const startTime = Date.now();

  try {
    const dashscopeKey = Deno.env.get("DASHSCOPE_API_KEY");
    if (!dashscopeKey) throw new Error("DASHSCOPE_API_KEY 未配置");

    const supabaseAdmin = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    const results: Array<{ slug: string; url: string; error?: string }> = [];
    let success = 0;
    let failed = 0;

    // 逐个生成（通义万相 QPS 限制）
    for (const item of SEED_DESCRIPTIONS) {
      try {
        console.log(`生成: ${item.slug}`);
        const { data: imageData } = await generateImage(dashscopeKey, {
          prompt: item.prompt,
          size: "1024*1024",
          n: 1,
          style: "<photography>",
        });

        const fileName = `seed/${item.slug}.png`;
        const { error: uploadError } = await supabaseAdmin.storage
          .from("clothing-images")
          .upload(fileName, imageData, {
            contentType: "image/png",
            upsert: true,
          });

        if (uploadError) throw uploadError;

        const { data: publicUrl } = supabaseAdmin.storage
          .from("clothing-images")
          .getPublicUrl(fileName);

        results.push({ slug: item.slug, url: publicUrl.publicUrl });
        success++;
        console.log(`完成: ${item.slug} (${success}/62)`);

        // 控制频率（免费版 QPS≈2）
        await new Promise((r) => setTimeout(r, 1500));
      } catch (err: any) {
        failed++;
        results.push({ slug: item.slug, url: "", error: err.message });
        console.error(`失败: ${item.slug} - ${err.message}`);
      }
    }

    const elapsed = ((Date.now() - startTime) / 1000).toFixed(1);
    return new Response(
      JSON.stringify({
        total: SEED_DESCRIPTIONS.length,
        success,
        failed,
        elapsedSeconds: parseFloat(elapsed),
        results,
      }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (error: any) {
    return new Response(
      JSON.stringify({ error: error.message }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
