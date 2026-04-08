const { GoogleGenAI } = require("@google/genai");
const fs = require("fs");
const path = require("path");
const https = require("https");
const http = require("http");

const API_KEY = process.env.GOOGLE_GENERATIVE_AI_API_KEY || process.env.GEMINI_API_KEY;
if (!API_KEY) {
  console.error("Error: GOOGLE_GENERATIVE_AI_API_KEY is not set.");
  process.exit(1);
}

const ai = new GoogleGenAI({ apiKey: API_KEY });

const imageDir = __dirname;
const imageFiles = [
  "רונן- שחקן מכבי חיפה 2.png",
  "רונן- שחקן מכבי חיפה 3.png",
  "רונן- שחקן מכבי חיפה 4.png",
  "רונן- שחקן מכבי חיפה 5.png",
  "רונן- שחקן מכבי חיפה 6.png",
];

function downloadFile(url, destPath) {
  return new Promise((resolve, reject) => {
    const protocol = url.startsWith("https") ? https : http;
    const file = fs.createWriteStream(destPath);
    protocol.get(url, (res) => {
      res.pipe(file);
      file.on("finish", () => { file.close(); resolve(); });
    }).on("error", reject);
  });
}

async function generateVideo() {
  console.log("Reading images...");

  const images = imageFiles.map((file) => {
    const filePath = path.join(imageDir, file);
    const data = fs.readFileSync(filePath).toString("base64");
    return {
      image: {
        imageBytes: data,
        mimeType: "image/png",
      },
    };
  });

  const prompt = `Create a realistic cinematic football highlight video of Ronen, the bald man wearing Maccabi Haifa #20 green jersey with VOLVO sponsor. Show him running with the ball, heading toward goal, receiving medical treatment on the pitch, and celebrating with teammates. The stadium is packed with Maccabi Haifa green-and-white fans. Make it a dramatic match highlight reel.`;

  console.log("Sending request to Gemini Veo 2...");

  let operation;
  try {
    operation = await ai.models.generateVideos({
      model: "veo-2.0-generate-001",
      prompt,
      image: images[0].image, // primary reference image
      config: {
        numberOfVideos: 1,
        durationSeconds: 8,
        aspectRatio: "16:9",
        personGeneration: "allow_adult",
      },
    });
  } catch (err) {
    console.error("Failed to start generation:", err.message);
    if (err.message) console.error(err.message);
    process.exit(1);
  }

  console.log("Generation started, polling...");

  while (!operation.done) {
    await new Promise((r) => setTimeout(r, 5000));
    operation = await ai.operations.get({ operation });
    process.stdout.write(".");
  }
  console.log("\nDone!");

  const videos = operation.response?.generatedVideos;
  if (!videos || videos.length === 0) {
    console.error("No videos returned:", JSON.stringify(operation, null, 2));
    process.exit(1);
  }

  const videoUri = videos[0].video?.uri;
  if (!videoUri) {
    console.error("No video URI:", JSON.stringify(videos[0], null, 2));
    process.exit(1);
  }

  const outputPath = path.join(imageDir, "ronen-maccabi-haifa.mp4");
  const downloadUrl = `${videoUri}&key=${API_KEY}`;
  console.log("Downloading video...");
  await downloadFile(downloadUrl, outputPath);
  console.log(`\nVideo saved to: ${outputPath}`);
}

generateVideo();
