db = db.getSiblingDB("retail_db");
db.reviews.drop();

// Collection with $jsonSchema validator
db.createCollection("reviews", {
  validator: { $jsonSchema: {
    bsonType: "object",
    required: ["sku", "customer", "rating", "comment", "createdAt"],
    properties: {
      sku:       { bsonType: "string" },
      customer:  { bsonType: "string" },
      rating:    { bsonType: "number", minimum: 1, maximum: 5 },
      comment:   { bsonType: "string" },
      createdAt: { bsonType: "date" }
    }
  }}
});

// insertMany
db.reviews.insertMany([
  { sku: "SKU001", customer: "Arun",  rating: 5, comment: "Smooth and responsive",  createdAt: new Date() },
  { sku: "SKU001", customer: "Divya", rating: 4, comment: "Good battery life",      createdAt: new Date() },
  { sku: "SKU002", customer: "Karthik", rating: 3, comment: "Useful but dense",     createdAt: new Date() },
  { sku: "SKU005", customer: "Meena", rating: 5, comment: "Great quality rice",     createdAt: new Date() },
  { sku: "SKU008", customer: "Ravi",  rating: 2, comment: "Armrest came loose",     createdAt: new Date() }
]);

// Validation in action (this insert is rejected: rating 9)
try {
  db.reviews.insertOne({ sku: "SKU001", customer: "Test", rating: 9, comment: "bad", createdAt: new Date() });
} catch (e) { print("Validation error: " + e.message); }

// find
print("--- Reviews for SKU001 ---");
printjson(db.reviews.find({ sku: "SKU001" }).toArray());
print("--- Rating >= 4 ---");
printjson(db.reviews.find({ rating: { $gte: 4 } }, { _id: 0, sku: 1, rating: 1 }).toArray());

// updateOne
db.reviews.updateOne({ customer: "Ravi" }, { $set: { rating: 3, comment: "Replaced armrest, now fine" } });
printjson(db.reviews.findOne({ customer: "Ravi" }));

// deleteOne
db.reviews.deleteOne({ customer: "Karthik" });
print("Remaining reviews: " + db.reviews.countDocuments());
