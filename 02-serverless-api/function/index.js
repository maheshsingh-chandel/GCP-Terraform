const { Firestore } = require("@google-cloud/firestore");

const db = new Firestore();
const collection = db.collection("items");

exports.handler = async (req, res) => {
  const id = (req.path || "/health").replace(/^\//, "") || "health";

  if (req.method === "GET" && id === "health") {
    return res.status(200).json({ ok: true });
  }

  if (req.method === "GET") {
    const doc = await collection.doc(id).get();
    return doc.exists ? res.status(200).json(doc.data()) : res.status(404).json({ message: "Not found" });
  }

  if (req.method === "POST") {
    const item = { ...(req.body || {}), id, updatedAt: new Date().toISOString() };
    await collection.doc(id).set(item);
    return res.status(201).json(item);
  }

  if (req.method === "DELETE") {
    await collection.doc(id).delete();
    return res.status(204).send("");
  }

  return res.status(405).json({ message: "Method not allowed" });
};
