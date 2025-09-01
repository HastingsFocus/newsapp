const admin = require("firebase-admin");
const axios = require("axios");
const cheerio = require("cheerio");
const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();
const NEWS_API_KEY = "3c9f3589c3f0428a8d0979eb9c75958a";
const categories = ["politics", "agriculture", "sports", "business", "religion"];

// Fetch full content only if missing
async function fetchFullContent(url) {
  try {
    const { data: html } = await axios.get(url);
    const $ = cheerio.load(html);
    const paragraphs = $("p").map((i, el) => $(el).text()).get();
    const text = paragraphs.join("\n\n").trim();
    return text || null;
  } catch (error) {
    console.error(`Failed to fetch full content for ${url}:`, error.message);
    return null;
  }
}

async function fetchNews() {
  try {
    console.log("⏳ Fetching news...");

    const response = await axios.get(
      `https://newsapi.org/v2/top-headlines?country=us&pageSize=100&apiKey=${NEWS_API_KEY}`
    );
    const articles = response.data.articles;

    const categorizedArticles = { politics: [], agriculture: [], sports: [], business: [], religion: [], general: [] };

    for (const article of articles) {
      if (!article.url) continue;
      const title = article.title ? article.title.toLowerCase() : "";
      const description = article.description ? article.description.toLowerCase() : "";
      let category = "general";

      if (title.includes("election") || description.includes("government") || title.includes("politic")) category = "politics";
      else if (title.includes("farm") || description.includes("agriculture") || description.includes("crop")) category = "agriculture";
      else if (title.includes("football") || description.includes("sport") || description.includes("soccer") || description.includes("basketball")) category = "sports";
      else if (title.includes("business") || description.includes("market") || description.includes("stocks") || description.includes("finance") || description.includes("economy")) category = "business";
      else if (title.includes("religion") || description.includes("church") || description.includes("god") || description.includes("faith")) category = "religion";

      categorizedArticles[category].push(article);
    }

    for (const cat of categories) {
      const needed = 5 - categorizedArticles[cat].length;
      if (needed > 0) {
        const generalArticles = categorizedArticles["general"].splice(0, needed);
        categorizedArticles[cat].push(...generalArticles);
      }
    }

    let savedCount = 0;
    for (const cat of categories) {
      for (const article of categorizedArticles[cat]) {
        const docId = encodeURIComponent(article.url);
        const docRef = db.collection("news").doc(docId);
        const docSnap = await docRef.get();

        // Only fetch full content if missing in Firestore
        let content = article.content || "";
        if (!content && (!docSnap.exists || !docSnap.data()?.content)) {
          const fullContent = await fetchFullContent(article.url);
          if (fullContent) content = fullContent;
        }

        await docRef.set({
          title: article.title || "",
          description: article.description || "",
          content: content || "",
          author: article.author || "",
          url: article.url || "",
          image: article.urlToImage || "",
          publishedAt: article.publishedAt || "",
          category: cat,
          source: article.source ? article.source.name : "",
        }, { merge: true });

        savedCount++;
      }
    }

    console.log(`✅ ${savedCount} news articles saved with full content!`);
  } catch (error) {
    console.error("❌ Error fetching news:", error);
  }
}

// Run immediately once
fetchNews();

// Then run every hour
setInterval(fetchNews, 60 * 60 * 1000);
