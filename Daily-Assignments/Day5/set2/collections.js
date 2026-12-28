db = db.getSiblingDB("bank_db");
db.activity_logs.drop();


db.createCollection("activity_logs", { capped: true, size: 1048576, max: 100 });

const events = ["login", "login", "balance_check"];
const docs = [];
for (let i = 0; i < 20; i++) {
  docs.push({
    customerId: i % 2 === 0 ? "C101" : "C102",
    event: events[i % 3],
    device: i % 2 === 0 ? "mobile" : "web",
    ip: "10.0.0." + (i + 1),
    timestamp: new Date(Date.now() - (20 - i) * 3600 * 1000)
  });
}
db.activity_logs.insertMany(docs);
print("Total documents: " + db.activity_logs.countDocuments());
print("Is capped: " + db.activity_logs.isCapped());


printjson(
  db.activity_logs
    .find({ customerId: "C101", event: "login" }, { _id: 0, customerId: 1, event: 1, timestamp: 1 })
    .sort({ timestamp: -1 })
    .limit(5)
    .toArray()
);
