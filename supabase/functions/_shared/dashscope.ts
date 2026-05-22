// 通义万相（DashScope）文生图公共模块
// 模型: wanx2.1-t2i-turbo — 速度快，适合批量

const DASHSCOPE_API_URL = "https://dashscope.aliyuncs.com/api/v1/services/aigc/text2image/image-synthesis";

interface ImageGenOptions {
  prompt: string;
  size?: string;       // 默认 "1024*1024"
  n?: number;          // 生成数量，默认 1
  style?: string;      // 风格，默认 "<photography>"
}

interface DashScopeTaskResponse {
  output: {
    task_id: string;
    task_status: "PENDING" | "RUNNING" | "SUCCEEDED" | "FAILED";
    results?: Array<{ url: string }>;
    message?: string;
  };
}

/**
 * 调用通义万相文生图，轮询直到完成，返回生成的图片 data
 */
export async function generateImage(
  apiKey: string,
  options: ImageGenOptions
): Promise<{ data: Uint8Array; format: string }> {
  const { prompt, size = "1024*1024", n = 1, style = "<photography>" } = options;

  // 1. 提交任务
  const submitBody = {
    model: "wanx2.1-t2i-turbo",
    input: {
      prompt: style + " " + prompt,
      negative_prompt: "模糊, 变形, 丑陋, 低画质, 水印, 文字, 拼贴画",
    },
    parameters: {
      size,
      n,
      prompt_extend: true,
      watermark: false,
    },
  };

  const submitRes = await fetch(DASHSCOPE_API_URL, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "Authorization": `Bearer ${apiKey}`,
      "X-DashScope-Async": "enable",
    },
    body: JSON.stringify(submitBody),
  });

  if (!submitRes.ok) {
    const err = await submitRes.text();
    throw new Error(`DashScope 提交失败: ${submitRes.status} ${err}`);
  }

  const submitData: DashScopeTaskResponse = await submitRes.json();
  const taskId = submitData.output.task_id;

  // 2. 轮询等待完成
  let attempts = 0;
  const maxAttempts = 30; // 最多等 60 秒

  while (attempts < maxAttempts) {
    await new Promise((r) => setTimeout(r, 2000)); // 每 2 秒查一次

    const pollRes = await fetch(
      `https://dashscope.aliyuncs.com/api/v1/tasks/${taskId}`,
      {
        headers: { "Authorization": `Bearer ${apiKey}` },
      }
    );

    if (!pollRes.ok) {
      throw new Error(`DashScope 轮询失败: ${pollRes.status}`);
    }

    const pollData: DashScopeTaskResponse = await pollRes.json();
    const status = pollData.output.task_status;

    if (status === "SUCCEEDED") {
      const resultUrl = pollData.output.results?.[0]?.url;
      if (!resultUrl) throw new Error("DashScope 返回无图片 URL");

      // 3. 下载生成的图片
      const imgRes = await fetch(resultUrl);
      if (!imgRes.ok) throw new Error(`下载图片失败: ${imgRes.status}`);

      const buffer = await imgRes.arrayBuffer();
      return {
        data: new Uint8Array(buffer),
        format: "image/png",
      };
    }

    if (status === "FAILED") {
      throw new Error(`DashScope 生成失败: ${pollData.output.message}`);
    }

    attempts++;
  }

  throw new Error("DashScope 任务超时");
}
