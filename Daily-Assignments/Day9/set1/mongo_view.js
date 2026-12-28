db = db.getSiblingDB("retailDB");
db.dropDatabase();
db.orders.insertMany([
  { _id: 1001, customer: "Arun",  status: "Pending" },
  { _id: 1002, customer: "Priya", status: "Pending" },
  { _id: 1003, customer: "Arun",  status: "Shipped" },
  { _id: 1004, customer: "Rahul", status: "Delivered" }
]);

db.createView("vw_order_status_counts", "orders", [
  { $group: { _id: "$status", orderCount: { $sum: 1 } } },
  { $project: { _id: 0, status: "$_id", orderCount: 1 } },
  { $sort: { status: 1 } }
]);

printjson(db.vw_order_status_counts.find().toArray());

db.orders.insertOne({ _id: 1005, customer: "Priya", status: "Pending" });
printjson(db.vw_order_status_counts.find().toArray());
