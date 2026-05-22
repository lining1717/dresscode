// 本地种子图片生成脚本 — 无超时限制
// 用法: SUPABASE_SERVICE_ROLE_KEY=eyJ... deno run --allow-net --allow-env generate-seeds.ts

export {};

const DASHSCOPE_KEY = "sk-4a0f0b7f4dd746dc82cb6f8c82bc1718";
const SUPABASE_URL = "https://vwtegbxzhkyynrblwjda.supabase.co";
const SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") || "";

// 62 件种子描述
const SEEDS: Array<{ slug: string; prompt: string }> = [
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
  { slug: "dress_black_dress", prompt: "一件黑色中长连衣裙，优雅简约风格，服装产品摄影，白色背景，自然光，高清细节，时尚杂志风格" },
  { slug: "dress_floral_dress", prompt: "一件红白碎花短款连衣裙，甜美优雅风格，服装产品摄影，白色背景，自然光，明亮色调" },
  { slug: "dress_white_shirtdress", prompt: "一件白色棉质衬衫式连衣裙，简约商务风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "dress_black_askirt", prompt: "一条黑色棉质A字半身裙，简约优雅风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "dress_beige_pleated", prompt: "一条米色百褶中长半身裙，甜美优雅风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "dress_grey_check", prompt: "一条灰黑格纹羊毛半身裙，复古优雅风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "dress_black_pencil", prompt: "一条黑色修身包臀半身裙，优雅商务风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "dress_denim_skirt", prompt: "一条蓝色牛仔半身短裙，休闲街头风格，服装产品摄影，白色背景，自然光，高清细节" },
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
  { slug: "jumpsuit_black", prompt: "一件黑色V领连体长裤，优雅简约风格，服装产品摄影，白色背景，自然光，高清细节，时尚杂志风格" },
  { slug: "jumpsuit_denim_dungaree", prompt: "一件蓝色牛仔背带裤，复古休闲风格，服装产品摄影，白色背景，自然光，高清细节" },
  { slug: "shoes_white_sneakers", prompt: "一双白色皮质运动休闲鞋，简约百搭风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "shoes_black_oxford", prompt: "一双黑色正装牛津皮鞋，商务优雅风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "shoes_brown_loafers", prompt: "一双棕色皮质乐福鞋，商务休闲风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "shoes_black_heels", prompt: "一双黑色尖头细跟高跟鞋，优雅女性风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "shoes_black_boots", prompt: "一双黑色皮质切尔西短靴，休闲街头风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "shoes_beige_sandals", prompt: "一双米色皮质平底凉鞋，甜美休闲风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "shoes_black_chelsea", prompt: "一双黑色皮质切尔西靴，简约优雅风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "shoes_grey_runners", prompt: "一双灰色网面专业跑鞋，运动休闲风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "bag_black_tote", prompt: "一只黑色真皮大容量托特手提包，简约商务风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "bag_brown_tote", prompt: "一只棕色真皮托特手提包，休闲商务风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "bag_black_crossbody", prompt: "一只黑色真皮斜挎小方包，简约街头风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "bag_black_backpack", prompt: "一只黑色帆布双肩背包，休闲运动风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "bag_beige_canvas", prompt: "一只米色帆布托特包，简约休闲风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "bag_black_clutch", prompt: "一只黑色真皮手拿晚宴包，优雅精致风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "acc_grey_scarf", prompt: "一条灰色羊绒长款围巾，简约优雅风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "acc_black_sunglasses", prompt: "一副黑色经典款飞行员墨镜，简约街头风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "acc_silver_watch", prompt: "一只银色金属表带简约手表，商务优雅风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "acc_pearl_necklace", prompt: "一条白色珍珠锁骨链项链，优雅甜美风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "acc_black_cap", prompt: "一顶黑色棉质棒球帽，休闲运动风格，产品摄影，白色背景，自然光，高清细节" },
  { slug: "acc_beige_strawhat", prompt: "一顶米色草编宽檐遮阳帽，甜美度假风格，产品摄影，白色背景，自然光，暖色调" },
];

async function generateImage(prompt: string): Promise<Uint8Array> {
  const body = {
    model: "wanx2.1-t2i-turbo",
    input: {
      prompt: "<photography> " + prompt,
      negative_prompt: "模糊, 变形, 丑陋, 低画质, 水印, 文字, 拼贴画",
    },
    parameters: {
      size: "1024*1024",
      n: 1,
      prompt_extend: true,
      watermark: false,
    },
  };

  const submitRes = await fetch(
    "https://dashscope.aliyuncs.com/api/v1/services/aigc/text2image/image-synthesis",
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Authorization": `Bearer ${DASHSCOPE_KEY}`,
        "X-DashScope-Async": "enable",
      },
      body: JSON.stringify(body),
    }
  );

  if (!submitRes.ok) {
    throw new Error(`提交失败: ${submitRes.status} ${await submitRes.text()}`);
  }

  const submitData = await submitRes.json();
  const taskId = submitData.output.task_id;

  // 轮询
  for (let i = 0; i < 30; i++) {
    await new Promise((r) => setTimeout(r, 2000));
    const pollRes = await fetch(
      `https://dashscope.aliyuncs.com/api/v1/tasks/${taskId}`,
      { headers: { Authorization: `Bearer ${DASHSCOPE_KEY}` } }
    );
    const pollData = await pollRes.json();
    if (pollData.output.task_status === "SUCCEEDED") {
      const url = pollData.output.results?.[0]?.url;
      if (!url) throw new Error("无图片URL");
      const imgRes = await fetch(url);
      return new Uint8Array(await imgRes.arrayBuffer());
    }
    if (pollData.output.task_status === "FAILED") {
      throw new Error(`生成失败: ${pollData.output.message}`);
    }
  }
  throw new Error("超时");
}

async function uploadToStorage(slug: string, data: Uint8Array): Promise<string> {
  if (!SERVICE_ROLE_KEY) {
    throw new Error("请设置 SUPABASE_SERVICE_ROLE_KEY 环境变量");
  }

  const fileName = `seed/${slug}.png`;
  const formData = new FormData();
  formData.append("file", new Blob([data as unknown as BlobPart], { type: "image/png" }), fileName);

  const res = await fetch(
    `${SUPABASE_URL}/storage/v1/object/clothing-images/${fileName}`,
    {
      method: "POST",
      headers: {
        Authorization: `Bearer ${SERVICE_ROLE_KEY}`,
        "x-upsert": "true",
      },
      body: formData,
    }
  );

  if (!res.ok) {
    const errText = await res.text();
    throw new Error(`上传失败: ${res.status} ${errText}`);
  }

  return `${SUPABASE_URL}/storage/v1/object/public/clothing-images/${fileName}`;
}

// 已存在的文件（跳过重新生成）
const EXISTING = new Set([
  "bottom_straight_jeans", "top_beige_knit", "top_black_polo", "top_black_tee",
  "top_black_turtleneck", "top_blue_stripe_shirt", "top_blue_stripe_tee",
  "top_denim_shirt", "top_grey_hoodie", "top_grey_tee", "top_white_blouse",
  "top_white_shirt", "top_white_tee",
]);

// 主流程
const results: Array<{ slug: string; url: string; error?: string }> = [];
let success = 0;
let failed = 0;

for (let i = 0; i < SEEDS.length; i++) {
  const item = SEEDS[i];
  const idx = i + 1;
  
  if (EXISTING.has(item.slug)) {
    const url = `${SUPABASE_URL}/storage/v1/object/public/clothing-images/seed/${item.slug}.png`;
    results.push({ slug: item.slug, url });
    console.log(`[${idx}/62] 跳过（已存在）: ${item.slug}`);
    continue;
  }
  
  try {
    console.log(`[${idx}/62] 生成: ${item.slug}`);
    const imageData = await generateImage(item.prompt);
    console.log(`[${idx}/62] 上传: ${item.slug} (${imageData.length} bytes)`);
    const url = await uploadToStorage(item.slug, imageData);
    results.push({ slug: item.slug, url });
    success++;
    console.log(`[${idx}/62] 完成: ${item.slug}`);

    // 控制频率
    if (idx < SEEDS.length) {
      console.log(`  等待1.5秒...`);
      await new Promise((r) => setTimeout(r, 1500));
    }
  } catch (err: any) {
    failed++;
    results.push({ slug: item.slug, url: "", error: err.message });
    console.error(`[${idx}/62] 失败: ${item.slug} - ${err.message}`);
  }
}

console.log(`\n========== 完成 ==========`);
console.log(`成功: ${success}, 失败: ${failed}`);
console.log(JSON.stringify(results, null, 2));
