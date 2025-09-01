/**
 * Firebase Cloud Functions (v1)
 * Fetch & Store News Articles
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");
const axios = require("axios");

admin.initializeApp();
const db = admin.firestore();

// Manual trigger function to fetch news
exports.fetchNewsNow = functions.https.onRequest(async (req, res) => {
  try {
    const apiKey = "3c9f3589c3f0428a8d0979eb9c75958a"; // 🔹 Replace with your free API key
    const url = "https://newsapi.org/v2/top-headlines?country=us&apiKey=" + apiKey;

    const response = await axios.get(url);
    const articles = response.data.articles;

    for (let i = 0; i < articles.length; i++) {
      const article = articles[i];
      if (!article.url) continue; // Skip if no URL

      // Categorization logic
      let category = "general";
      const title = article.title ? article.title.toLowerCase() : "";
      const description = article.description ? article.description.toLowerCase() : "";

      if (title.indexOf("election") !== -1 || description.indexOf("government") !== -1) {
        category = "political";
      } else if (title.indexOf("farm") !== -1 || description.indexOf("agriculture") !== -1) {
        category = "agriculture";
      } else if (title.indexOf("football") !== -1 || description.indexOf("sport") !== -1) {
        category = "sports";
      }

      // Use article URL as unique ID to prevent duplicates
      const docId = encodeURIComponent(article.url);
      await db.collection("news").doc(docId).set({
        title: article.title,
        description: article.description,
        url: article.url,
        image: article.urlToImage,
        publishedAt: article.publishedAt,
        category: category,
        source: article.source ? article.source.name : "",
      }, { merge: true });
    }

    res.send("✅ News fetched and saved successfully (no duplicates)!");
  } catch (error) {
    console.error("❌ Error fetching news:", error);
    res.status(500).send("Error fetching news.");
  }
});
