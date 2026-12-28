db = db.getSiblingDB("retailDB");
db.orders.drop();

const price = { "Laptop": 50000, "Smartphone": 20000, "Headphones": 2000,
  "Office Chair": 7000, "Study Table": 9000, "Backpack": 1500, "Water Bottle": 500 };

function order(id, city, date, items) {
  return { _id: id, city: city, orderDate: ISODate(date),
    items: items.map(([product, qty]) => ({ product, qty, price: price[product] })) };
}

db.orders.insertMany([
  order(1001, "Chennai",   "2026-01-05", [["Laptop",1],["Headphones",2]]),
  order(1002, "Bengaluru", "2026-01-12", [["Smartphone",1],["Backpack",2]]),
  order(1003, "Mumbai",    "2026-01-20", [["Office Chair",2]]),
  order(1004, "Chennai",   "2026-02-03", [["Study Table",1],["Water Bottle",4]]),
  order(1005, "Chennai",   "2026-02-14", [["Smartphone",1]]),
  order(1006, "Bengaluru", "2026-02-22", [["Headphones",3]]),
  order(1007, "Chennai",   "2026-03-02", [["Backpack",1],["Water Bottle",2]]),
  order(1008, "Bengaluru", "2026-03-10", [["Laptop",1]]),
  order(1009, "Bengaluru", "2026-03-18", [["Office Chair",1]]),
  order(1010, "Chennai",   "2026-03-25", [["Headphones",1]]),
  order(1011, "Mumbai",    "2026-04-04", [["Study Table",2]]),
  order(1012, "Bengaluru", "2026-04-11", [["Smartphone",2]]),
  order(1013, "Chennai",   "2026-04-19", [["Laptop",1],["Backpack",1]])
]);

const year2026 = { $match: { orderDate: {
  $gte: ISODate("2026-01-01"), $lt: ISODate("2027-01-01") } } };
const lineValue = { $multiply: ["$items.qty", "$items.price"] };

print("1. Month-wise sales");
printjson(db.orders.aggregate([
  year2026,
  { $unwind: "$items" },
  { $group: { _id: { $dateToString: { format: "%Y-%m", date: "$orderDate" } },
              totalSales: { $sum: lineValue } } },
  { $sort: { _id: 1 } }
]).toArray());

print("2. Top 5 products by revenue");
printjson(db.orders.aggregate([
  year2026,
  { $unwind: "$items" },
  { $group: { _id: "$items.product", revenue: { $sum: lineValue } } },
  { $sort: { revenue: -1 } },
  { $limit: 5 }
]).toArray());

print("3. Average basket value per city");
printjson(db.orders.aggregate([
  year2026,
  { $group: { _id: "$city", avgBasketValue: { $avg: { $sum: {
      $map: { input: "$items", as: "i",
              in: { $multiply: ["$$i.qty", "$$i.price"] } } } } } } },
  { $sort: { avgBasketValue: -1 } },
  { $project: { avgBasketValue: { $round: ["$avgBasketValue", 2] } } }
]).toArray());
